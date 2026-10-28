import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/workspace_firestore.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/workspaces/domain/workspace_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class WorkspaceRepository extends BaseRepository {
  WorkspaceRepository(
    super._appStateDao,
    this._syncService,
    this._workspaceDao,
  );

  final SyncService _syncService;
  final WorkspaceDao _workspaceDao;

  Future<Result<Workspace>> create({bool enqueue = true}) async {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());

    final now = DateTime.now();
    final workspace = Workspace(
      uuid: const Uuid().v4(),
      ownerUuid: user.uuid,
      userUuid: user.uuid,
      currencyCode: WorkspaceConstants.defaultCurrencyCode,
      allowMembers: WorkspaceConstants.defaultAllowMembers,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(() async {
      await _workspaceDao.create(workspace.toCompanion(true));
      await appStateDao.setActiveWorkspaceUuid(workspace.uuid);
    });
    if (result.isFailure) return Failure(result.errorOrNull!);

    if (enqueue) await _enqueue('create', workspace);

    return Success(workspace);
  }

  Future<void> _enqueue(String action, Workspace ws) async {
    final result = await _syncService.enqueue(
      entityType: 'workspaces',
      entityUuid: ws.uuid,
      action: action,
      payload: WorkspaceFirestore.toFirestore(ws),
    );
    if (result.isFailure) {
      debugPrint(
        'enqueue failed for workspaces/$action: ${result.errorOrNull}',
      );
    }
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(appStateDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(workspaceDaoProvider),
  );
});
