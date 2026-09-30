import 'package:efin/core/error/app_error.dart';
import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/workspace.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class WorkspaceRepository extends BaseRepository {
  final LocalDataSource _isarService;
  final PreferencesService _prefs;

  WorkspaceRepository(this._isarService, this._prefs);

  Future<AppError?> create() async {
    try {
      final currentUser = await _isarService.getUserById(0);
      if (currentUser == null) return CurrentUserNotFound();

      final now = DateTime.now();
      final workspace = Workspace()
        ..uuid = const Uuid().v4()
        ..ownerId = currentUser.uuid
        ..name = "Личное пространство"
        ..allowMembers = false
        ..createdAt = now
        ..updatedAt = now;

      return await safeWrite(() async {
        await _isarService.putWorkspace(workspace);
        await _prefs.setActiveWorkspaceUuid(workspace.uuid);
      });
    } catch (_) {
      return DatabaseError();
    }
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
