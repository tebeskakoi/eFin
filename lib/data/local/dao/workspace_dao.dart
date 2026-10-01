import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/workspace_table.dart';

part 'workspace_dao.g.dart';

@DriftAccessor(tables: [Workspaces])
class WorkspaceDao extends DatabaseAccessor<AppDatabase> with _$WorkspaceDaoMixin {
  WorkspaceDao(super.db);

  Future<void> create(WorkspacesCompanion workspace) => into(workspaces).insert(workspace);
  Future<bool> existsByUuid(String uuid) => managers.workspaces.filter((w) => w.uuid(uuid)).exists();
}
