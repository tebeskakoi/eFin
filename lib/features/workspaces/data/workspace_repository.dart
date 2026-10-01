import 'package:drift/drift.dart';
import 'package:efin/core/error/app_error.dart';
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

  Future<AppError?> create() async {
    try {
      final currentUser = await _userDao.getUser();
      if (currentUser == null) return CurrentUserNotFound();

      final now = DateTime.now();
      final workspace = WorkspacesCompanion.insert(
        uuid: const Uuid().v4(),
        ownerId: currentUser.uuid,
        name: 'Личное пространство',
        allowMembers: Value(false),
        createdAt: now,
        updatedAt: now,
      );

      return await safeWrite(() async {
        await _workspaceDao.createWorkspace(workspace);
        await _prefs.setActiveWorkspaceUuid(workspace.uuid.value);
      });
    } catch (_) {
      return DatabaseError();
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
