import 'package:drift/drift.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/local/dao/user_dao.dart';
import 'package:efin/data/local/dao/workspace_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class WorkspaceRepository extends BaseRepository {
  final WorkspaceDao _workspaceDao;
  final UserDao _userDao;
  final PreferencesService _prefs;

  WorkspaceRepository(this._workspaceDao, this._userDao, this._prefs);

  Future<Result<AppError?>> create() async {
    try {
      final currentUser = await _userDao.getCurrent();
      if (currentUser == null) return Failure(CurrentUserNotFound());

      final workspace = WorkspacesCompanion.insert(
        uuid: const Uuid().v4(),
        ownerUuid: currentUser.uuid,
        allowMembers: Value(false),
      );

      return await safeWrite(() async {
        await _workspaceDao.create(workspace);
        await _prefs.setActiveWorkspaceUuid(workspace.uuid.value);
      });
    } catch (_) {
      return Failure(DatabaseError());
    }
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(workspaceDaoProvider),
    ref.read(userDaoProvider),
    ref.read(preferencesServiceProvider),
  );
});
