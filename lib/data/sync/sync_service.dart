import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SyncService extends BaseRepository {
  SyncService(this._pendingOperationDao, this._appStateDao);

  final PendingOperationDao _pendingOperationDao;
  final AppStateDao _appStateDao;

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

    return await safeWrite(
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
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.read(pendingOperationDaoProvider),
    ref.read(appStateDaoProvider),
  );
});
