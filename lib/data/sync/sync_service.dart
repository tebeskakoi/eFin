import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SyncService extends BaseRepository {
  SyncService(super._appStateDao, this._pendingOperationDao, this._cloudDao);

  final PendingOperationDao _pendingOperationDao;
  final CloudDao _cloudDao;

  Timer? _debounce;

  void _scheduleSyncNow() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () {
      syncNow();
    });
  }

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

  Stream<Result<int>> watchCount() =>
      _pendingOperationDao.watchCount().asyncMap((c) => Success(c));

  Future<Result<AppError?>> syncNow() async {
    final pendingResult = await safeRead(
      () => _pendingOperationDao.getPending(limit: 300),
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

  void dispose() {
    _debounce?.cancel();
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    ref.read(appStateDaoProvider),
    ref.read(pendingOperationDaoProvider),
    ref.read(cloudDaoProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
