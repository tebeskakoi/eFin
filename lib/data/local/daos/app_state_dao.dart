import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/app_state_table.dart';

part 'app_state_dao.g.dart';

@DriftAccessor(tables: [AppState])
class AppStateDao extends DatabaseAccessor<AppDatabase>
    with _$AppStateDaoMixin {
  AppStateDao(super.db);

  Future<Workspace?> getActiveWorkspace() async {
    final result = await managers.appState
        .withReferences((p) => p(activeWorkspaceUuid: true))
        .getSingleOrNull();
    return result?.$2.activeWorkspaceUuid?.prefetchedData?.firstOrNull;
  }

  Future<void> setActiveWorkspaceUuid(String workspaceUuid) => into(appState)
      .insertOnConflictUpdate(
        AppStateCompanion.insert(activeWorkspaceUuid: Value(workspaceUuid)),
      );
}
