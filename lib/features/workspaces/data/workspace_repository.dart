import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/workspace.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum WorkspaceError { userNotFound, databaseError }

class WorkspaceRepository extends BaseRepository<WorkspaceError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  WorkspaceRepository(this._isarService, this._prefs)
    : super(WorkspaceError.databaseError);

  Future<WorkspaceError?> create() async {
    try {
      final currentUser = await _isarService.getUser(0);
      if (currentUser == null) return WorkspaceError.userNotFound;

      final now = DateTime.now();
      final workspace = Workspace()
        ..uuid = const Uuid().v4()
        ..ownerId = currentUser.uuid
        ..name = "Личное пространство"
        ..createdAt = now
        ..updatedAt = now;

      return await safeWrite(() async {
        await _isarService.putWorkspace(workspace);
        await _prefs.setActiveWorkspaceUuid(workspace.uuid);
      });
    } catch (_) {
      return databaseError;
    }
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
