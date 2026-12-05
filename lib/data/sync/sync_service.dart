import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/category_dao.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/account_firestore.dart';
import 'package:fintuck/data/local/firestore/category_firestore.dart';
import 'package:fintuck/data/local/firestore/fund_firestore.dart';
import 'package:fintuck/data/local/firestore/transaction_firestore.dart';
import 'package:fintuck/data/local/firestore/transaction_fund_firestore.dart';
import 'package:fintuck/data/local/firestore/user_firestore.dart';
import 'package:fintuck/data/local/firestore/workspace_firestore.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SyncService extends BaseRepository {
  static const _batchSize = 300;
  static const _debounceDuration = Duration(seconds: 2);

  SyncService(
    super._appStateDao,
    this._analytics,
    this._cloudDao,
    this._pendingOperationDao,
    this._userDao,
    this._workspaceDao,
    this._accountDao,
    this._fundDao,
    this._categoryDao,
    this._transactionDao,
    this._transactionFundDao,
  );

  final Analytics _analytics;
  final CloudDao _cloudDao;
  final PendingOperationDao _pendingOperationDao;
  final UserDao _userDao;
  final WorkspaceDao _workspaceDao;
  final FundDao _fundDao;
  final AccountDao _accountDao;
  final CategoryDao _categoryDao;
  final TransactionDao _transactionDao;
  final TransactionFundDao _transactionFundDao;

  Timer? _debounce;
  bool _isSyncing = false;
  final List<StreamSubscription> _subs = [];

  late final Map<String, Future<void> Function(Map<String, dynamic>)>
  _pullHandlers = {
    'accounts': (d) async => _accountDao.applySyncChange(
      AccountFirestore.fromFirestore(d).toCompanion(false),
    ),
    'funds': (d) async => _fundDao.applySyncChange(
      FundFirestore.fromFirestore(d).toCompanion(false),
    ),
    'categories': (d) async => _categoryDao.applySyncChange(
      CategoryFirestore.fromFirestore(d).toCompanion(false),
    ),
    'transactions': (d) async => _transactionDao.applySyncChange(
      TransactionFirestore.fromFirestore(d).toCompanion(false),
    ),
    'transactionFunds': (d) async => _transactionFundDao.applySyncChange(
      TransactionFundFirestore.fromFirestore(d).toCompanion(false),
    ),
  };

  Future<Result<AppError?>> enqueue({
    required String entityType,
    String? entityUuid,
    required String action,
  }) async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final onlineUserResult = await _getActiveOnlineUser();
    if (onlineUserResult.isFailure) {
      return Failure(onlineUserResult.errorOrNull!);
    }
    final user = onlineUserResult.valueOrNull;
    if (user == null) return const Success(null);

    final pendingOperation = PendingOperationsCompanion.insert(
      uuid: const Uuid().v4(),
      userFirebaseUid: user.firebaseUid!,
      workspaceUuid: ws.uuid,
      entityType: entityType,
      entityUuid: Value(entityUuid),
      action: action,
    );

    final result = await safeWrite(
      () => _pendingOperationDao.enqueue(pendingOperation),
    );
    if (result.isSuccess) _scheduleSyncNow();
    return result;
  }

  Future<Result<AppError?>> syncNow() async {
    final onlineUserResult = await _getActiveOnlineUser();
    if (onlineUserResult.isFailure) {
      return Failure(onlineUserResult.errorOrNull!);
    }
    if (onlineUserResult.valueOrNull == null) return const Success(null);

    int iterations = 0;
    const maxIterations = 100;

    while (iterations < maxIterations) {
      iterations++;

      final pendingResult = await safeRead(
        () => _pendingOperationDao.getPending(limit: _batchSize),
      );
      if (pendingResult.isFailure) return Failure(pendingResult.errorOrNull!);
      final pending = pendingResult.valueOrNull!;
      if (pending.isEmpty) return const Success(null);

      FirebaseCrashlytics.instance.log(
        'Sync: Started push, ops count: ${pending.length}',
      );
      FirebaseCrashlytics.instance.setCustomKey(
        'pending_ops_count',
        pending.length,
      );

      try {
        await _cloudDao.writeBatch(pending);
      } on FirebaseException {
        return Failure(DatabaseError());
      } catch (e, st) {
        debugPrint('syncNow err: $e\n$st');
        return Failure(DatabaseError());
      }

      final deleteResult = await safeWrite(
        () => _pendingOperationDao.deleteByUuids(
          pending.map((op) => op.uuid).toList(),
        ),
      );
      if (deleteResult.isFailure) return deleteResult;
    }

    debugPrint(
      'syncNow: maxIterations reached ($maxIterations), queue may not be empty',
    );
    return const Success(null);
  }

  Future<Result<AppError?>> downloadAllData(String userFirebaseUid) async {
    final userDataResult = await safeRead(
      () => _cloudDao.getUser(userFirebaseUid),
    );
    if (userDataResult.isFailure) return Failure(userDataResult.errorOrNull!);
    final userData = userDataResult.valueOrNull;
    if (userData == null) return Failure(UserNotFound());
    final user = UserFirestore.fromFirestore(userData);

    final wsDataResult = await safeRead(
      () => _cloudDao.getWorkspacesByOwnerUuid(user.uuid),
    );
    if (wsDataResult.isFailure) return Failure(wsDataResult.errorOrNull!);
    final wsData = wsDataResult.valueOrNull!;
    if (wsData.isEmpty) return Failure(WorkspacesNotFound());
    final ws = WorkspaceFirestore.fromFirestore(wsData.first, user.uuid);

    return safeRead(() async {
      await _userDao.create(user.toCompanion(true));
      await _workspaceDao.create(ws.toCompanion(true));

      for (final entry in _pullHandlers.entries) {
        final docs = await _cloudDao.query(
          workspaceUuid: ws.uuid,
          collection: entry.key,
        );
        for (final data in docs) {
          await entry.value(data);
        }
      }

      await appStateDao.setActiveUserUuid(user.uuid);
      await appStateDao.setActiveWorkspaceUuid(ws.uuid);
      await appStateDao.setLastSyncAt(DateTime.now());
      return null;
    });
  }

  Future<Result<AppError?>> pullChanges() async {
    final onlineUserResult = await _getActiveOnlineUser();
    if (onlineUserResult.isFailure) {
      return Failure(onlineUserResult.errorOrNull!);
    }
    if (onlineUserResult.valueOrNull == null) return const Success(null);
    final user = onlineUserResult.valueOrNull!;
    final uid = user.firebaseUid!;

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final lastSync = await appStateDao.getLastSyncAt();
    FirebaseCrashlytics.instance.log(
      'Sync: Started pull, lastSyncAt: $lastSync',
    );

    return safeRead(() async {
      final remoteUser = await _cloudDao.getUser(uid);
      if (remoteUser != null) {
        await _userDao.applySyncChange(
          UserFirestore.fromFirestore(remoteUser).toCompanion(true),
        );
      }

      final remoteWs = await _cloudDao.getWorkspace(ws.uuid);
      if (remoteWs != null) {
        await _workspaceDao.applySyncChange(
          WorkspaceFirestore.fromFirestore(
            remoteWs,
            user.uuid,
          ).toCompanion(true),
        );
      }

      for (final entry in _pullHandlers.entries) {
        final docs = await _cloudDao.query(
          workspaceUuid: ws.uuid,
          collection: entry.key,
          whereUpdatedAtAfter: lastSync,
        );
        for (final data in docs) {
          await entry.value(data);
        }
      }

      await appStateDao.setLastSyncAt(DateTime.now());
      return null;
    });
  }

  Future<Result<AppError?>> fullSync() async {
    if (_isSyncing) return const Success(null);
    _isSyncing = true;

    final trace = FirebasePerformance.instance.newTrace('sync_full');
    await trace.start();

    unawaited(_analytics.track(const SyncStarted()));

    try {
      final push = await syncNow();
      final pull = await pullChanges();
      return push.isFailure ? push : pull;
    } finally {
      _isSyncing = false;
      unawaited(_analytics.track(const SyncCompleted()));
      await trace.stop();
    }
  }

  Future<void> startRealtimeSync() async {
    if (_subs.isNotEmpty) return;

    final ws = (await requireWorkspace()).valueOrNull;
    final user = (await _getActiveOnlineUser()).valueOrNull;
    if (ws == null || user == null) return;

    final uid = user.firebaseUid!;

    _subs.add(
      _cloudDao.watchUser(uid).listen((data) async {
        if (data == null) return;
        await _userDao.applySyncChange(
          UserFirestore.fromFirestore(data).toCompanion(false),
        );
      }),
    );

    _subs.add(
      _cloudDao.watchWorkspace(ws.uuid).listen((data) async {
        if (data == null) return;
        await _workspaceDao.applySyncChange(
          WorkspaceFirestore.fromFirestore(data, user.uuid).toCompanion(false),
        );
      }),
    );

    for (final entry in _pullHandlers.entries) {
      _subs.add(
        _cloudDao.watch(workspaceUuid: ws.uuid, collection: entry.key).listen((
          docs,
        ) async {
          for (final d in docs) {
            await entry.value(d);
          }
        }),
      );
    }
  }

  Future<Result<AppError?>> pushAllLocalData() async {
    final trace = FirebasePerformance.instance.newTrace('sync_push_all');
    await trace.start();

    try {
      final wsResult = await requireWorkspace();
      if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
      final ws = wsResult.valueOrNull!;

      final onlineUserResult = await _getActiveOnlineUser();
      if (onlineUserResult.isFailure) {
        return Failure(onlineUserResult.errorOrNull!);
      }
      final user = onlineUserResult.valueOrNull;
      if (user == null) return const Success(null);
      final uid = user.firebaseUid!;

      return await safeRead(() async {
        final accounts = await _accountDao.getByWorkspaceUuid(ws.uuid);
        final categories = await _categoryDao.getByWorkspaceUuid(ws.uuid);
        final transactions = await _transactionDao.getByWorkspaceUuid(ws.uuid);
        final tfs = await _transactionFundDao.getByWorkspaceUuid(ws.uuid);

        final operations = <PendingOperation>[];

        operations.add(_createOp(uid, ws.uuid, 'users', uid));
        operations.add(_createOp(uid, ws.uuid, 'workspaces', ws.uuid));

        for (final a in accounts) {
          operations.add(_createOp(uid, ws.uuid, 'accounts', a.uuid));
        }
        operations.add(_createOp(uid, ws.uuid, 'funds', null));
        for (final c in categories) {
          operations.add(_createOp(uid, ws.uuid, 'categories', c.uuid));
        }
        for (final t in transactions) {
          operations.add(_createOp(uid, ws.uuid, 'transactions', t.uuid));
        }
        for (final tf in tfs) {
          operations.add(_createOp(uid, ws.uuid, 'transactionFunds', tf.uuid));
        }

        const batchSize = 400;
        for (var i = 0; i < operations.length; i += batchSize) {
          final end = (i + batchSize < operations.length)
              ? i + batchSize
              : operations.length;
          final chunk = operations.sublist(i, end);
          await _cloudDao.writeBatch(chunk);
        }

        return null;
      });
    } finally {
      await trace.stop();
    }
  }

  Stream<Result<int>> watchCount() =>
      _pendingOperationDao.watchCount().asyncMap((c) => Success(c));

  void dispose() {
    _debounce?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  void _scheduleSyncNow() {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => syncNow());
  }

  Future<Result<User?>> _getActiveOnlineUser() async {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;

    if (user == null) return Failure(ActiveUserNotFound());
    if (user.firebaseUid == null) return const Success(null);

    return Success(user);
  }

  PendingOperation _createOp(
    String uid,
    String wsUuid,
    String type,
    String? entityUuid,
  ) {
    return PendingOperation(
      uuid: const Uuid().v4(),
      userFirebaseUid: uid,
      workspaceUuid: wsUuid,
      entityType: type,
      entityUuid: entityUuid,
      action: 'create',
      createdAt: DateTime.now(),
    );
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    ref.read(appStateDaoProvider),
    ref.read(analyticsProvider),
    ref.read(cloudDaoProvider),
    ref.read(pendingOperationDaoProvider),
    ref.read(userDaoProvider),
    ref.read(workspaceDaoProvider),
    ref.read(accountDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(categoryDaoProvider),
    ref.read(transactionDaoProvider),
    ref.read(transactionFundDaoProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
