import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SyncService extends BaseRepository {
  SyncService(this._pendingOperationDao, this._appStateDao, this._cloudDao);

  final PendingOperationDao _pendingOperationDao;
  final AppStateDao _appStateDao;
  final CloudDao _cloudDao;

  Timer? _debounce;

  void _scheduleSyncNow() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () {
      syncNow();
    });
  }

  Future<String> _getWorkspaceUuid() async =>
      (await WorkspaceInitializer.I.ensureWorkspace()).uuid;

  Future<Result<AppError?>> enqueue({
    required String entityType,
    required String entityUuid,
    required String action,
    String? payload,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();
    final currentUserResult = await safeRead(
      () async => Success(await _appStateDao.getActiveUser()),
    );
    if (currentUserResult.isFailure) {
      return Failure(currentUserResult.errorOrNull!);
    }
    final currentUser = currentUserResult.valueOrNull;
    if (currentUser == null) return Failure(CurrentUserNotFound());

    if (currentUser.firebaseUid == null) return Failure(OfflineUserNotSynced());

    final result = await safeWrite(
      () => _pendingOperationDao.enqueue(
        PendingOperationsCompanion.insert(
          uuid: const Uuid().v4(),
          userFirebaseUid: currentUser.firebaseUid!,
          workspaceUuid: workspaceUuid,
          entityType: entityType,
          entityUuid: entityUuid,
          action: action,
          payload: Value(payload),
        ),
      ),
    );

    if (result.isSuccess) _scheduleSyncNow();
    return result;
  }

  Future<Result<AppError?>> syncNow() async {
    final pendingResult = await safeRead(
      () async => Success(await _pendingOperationDao.getPending(limit: 400)),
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
    ref.read(pendingOperationDaoProvider),
    ref.read(appStateDaoProvider),
    ref.read(cloudDaoProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
