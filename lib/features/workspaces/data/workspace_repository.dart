import 'package:efin/data/local/models/workspace.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/local/isar_service.dart';

enum WorkspaceError {
  userNotFound,
  databaseError,
}

class WorkspaceRepository extends BaseRepository<WorkspaceError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  WorkspaceRepository(this._isarService, this._prefs)
    : super(WorkspaceError.databaseError);

  Future<WorkspaceError?> create() async {
    final currentUser = await _isarService.getUser(0);
    if (currentUser == null) return WorkspaceError.userNotFound;

    return safeWrite(() async {
      final workspace = Workspace()
        ..uuid = const Uuid().v4()
        ..ownerId = currentUser.uuid
        ..name = "Личное пространство"
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now();

      await _isarService.putWorkspace(workspace);
      await _prefs.setActiveWorkspaceUuid(workspace.uuid);
    });
  }
}

// Провайдер
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});