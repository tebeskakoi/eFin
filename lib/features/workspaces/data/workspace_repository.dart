import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class WorkspaceRepository extends BaseRepository {
  WorkspaceRepository(this._workspaceDao, this._userDao, this._appStateDao);

  final WorkspaceDao _workspaceDao;
  final UserDao _userDao;
  final AppStateDao _appStateDao;

  Future<Result<AppError?>> create() async {
    final currentUserResult = await safeRead(
      () async => Success(await _userDao.getCurrent()),
    );
    if (currentUserResult.isFailure) {
      return Failure(currentUserResult.errorOrNull!);
    }
    final currentUser = currentUserResult.valueOrNull;
    if (currentUser == null) return Failure(CurrentUserNotFound());

    final workspaceUuid = const Uuid().v4();

    return await safeWrite(() async {
      await _workspaceDao.create(
        WorkspacesCompanion.insert(
          uuid: workspaceUuid,
          ownerUuid: currentUser.uuid,
          allowMembers: const Value(false),
        ),
      );
      return await _appStateDao.setActiveWorkspaceUuid(workspaceUuid);
    });
  }

  Future<Result<List<Workspace>>> getAll() =>
      safeRead(() async => Success(await _workspaceDao.getAll()));
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(workspaceDaoProvider),
    ref.read(userDaoProvider),
    ref.read(appStateDaoProvider),
  );
});
