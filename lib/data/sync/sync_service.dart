import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SyncService extends BaseRepository {
  static const _batchSize = 300;
  static const _debounceDuration = Duration(seconds: 2);

  SyncService(
    super._appStateDao,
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

  Future<Result<AppError?>> enqueue({
    required String entityType,
    String? entityUuid,
    required String action,
    dynamic payload = const {},
  }) async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final activeUserResult = await safeRead(() => appStateDao.getActiveUser());
    if (activeUserResult.isFailure) {
      return Failure(activeUserResult.errorOrNull!);
    }
    final user = activeUserResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());
    if (user.firebaseUid == null) return const Success(null);

    final pendingOperation = PendingOperationsCompanion.insert(
      uuid: const Uuid().v4(),
      userFirebaseUid: user.firebaseUid!,
      workspaceUuid: ws.uuid,
      entityType: entityType,
      entityUuid: Value(entityUuid),
      action: action,
      payload: Value(jsonEncode(payload)),
    );

    final result = await safeWrite(
      () => _pendingOperationDao.enqueue(pendingOperation),
    );
    if (result.isSuccess) _scheduleSyncNow();
    return result;
  }

  Future<Result<AppError?>> syncNow() async {
    final onlineUserResult = await _getActiveOnlineUser();
    if (onlineUserResult.isFailure) return Failure(onlineUserResult.errorOrNull!);
    if (onlineUserResult.valueOrNull == null) return const Success(null);

    final pendingResult = await safeRead(
      () => _pendingOperationDao.getPending(limit: _batchSize),
    );
    if (pendingResult.isFailure) return Failure(pendingResult.errorOrNull!);
    final pending = pendingResult.valueOrNull!;

    if (pending.isEmpty) return const Success(null);

    final writeResult = await safeWrite(() => _cloudDao.writeBatch(pending));
    if (writeResult.isFailure) return writeResult;

    await _pendingOperationDao.deleteByUuids(
      pending.map((op) => op.uuid).toList(),
    );

    return const Success(null);
  }

  Future<Result<AppError?>> pullChanges() async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());
    if (user.firebaseUid == null) return const Success(null);

    final lastSync = await appStateDao.getLastSyncAt();
    final now = DateTime.now();
    final uid = user.firebaseUid!;

    return safeRead(() async {
      final remoteUser = await _cloudDao.getUser(uid);
      if (remoteUser != null) {
        await _userDao.applySyncChange(
          UserFirestore.fromFirestore(remoteUser).toCompanion(true),
        );
      }

      final remoteWs = await _cloudDao.getWorkspace(uid, ws.uuid);
      if (remoteWs != null) {
        await _workspaceDao.applySyncChange(
          WorkspaceFirestore.fromFirestore(remoteWs, user.uuid).toCompanion(true),
          user.uuid,
        );
      }

      final handlers = <String, Future<void> Function(Map<String, dynamic>)>{
        'accounts': (d) => _accountDao.applySyncChange(
          AccountFirestore.fromFirestore(d).toCompanion(true),
        ),
        'funds': (d) => _fundDao.applySyncChange(
          FundFirestore.fromFirestore(d).toCompanion(true),
        ),
        'categories': (d) => _categoryDao.applySyncChange(
          CategoryFirestore.fromFirestore(d).toCompanion(true),
        ),
        'transactions': (d) => _transactionDao.applySyncChange(
          TransactionFirestore.fromFirestore(d).toCompanion(true),
        ),
        'transactionFunds': (d) => _transactionFundDao.applySyncChange(
          TransactionFundFirestore.fromFirestore(d).toCompanion(false),
        ),
      };

      for (final entry in handlers.entries) {
        final docs = await _cloudDao.query(
          userFirebaseUid: uid,
          workspaceUuid: ws.uuid,
          collection: entry.key,
          whereUpdatedAtAfter: lastSync,
        );
        for (final data in docs) {
          await entry.value(data);
        }
      }

      await appStateDao.setLastSyncAt(now);
      return null;
    });
  }

  Future<Result<AppError?>> fullSync() async {
    if (_isSyncing) return const Success(null);
    _isSyncing = true;
    try {
      final pullResult = await pullChanges();
      if (pullResult.isFailure) return pullResult;
      return await syncNow();
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> startRealtimeSync() async {
    final user = await appStateDao.getActiveUser();
    final ws = await appStateDao.getActiveWorkspace();
    if (user?.firebaseUid == null || ws == null) return;

    final uid = user!.firebaseUid!;

    if (_subs.isNotEmpty) return;

    final handlers = <String, Future<void> Function(Map<String, dynamic>)>{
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

    _subs.add(
      _cloudDao.watchUser(uid).listen((data) async {
        if (data == null) return;
        await _userDao.applySyncChange(
          UserFirestore.fromFirestore(data).toCompanion(false),
        );
      }),
    );

    _subs.add(
      _cloudDao.watchWorkspace(uid, ws.uuid).listen((data) async {
        if (data == null) return;
        await _workspaceDao.applySyncChange(
          WorkspaceFirestore.fromFirestore(data, user.uuid).toCompanion(false),
          user.uuid,
        );
      }),
    );

    for (final entry in handlers.entries) {
      _subs.add(
        _cloudDao
            .watch(
              userFirebaseUid: uid,
              workspaceUuid: ws.uuid,
              collection: entry.key,
            )
            .listen((docs) async {
              for (final d in docs) {
                await entry.value(d);
              }
            }),
      );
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
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    ref.read(appStateDaoProvider),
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
