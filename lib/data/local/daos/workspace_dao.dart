import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';

part 'workspace_dao.g.dart';

@DriftAccessor(tables: [Workspaces])
class WorkspaceDao extends DatabaseAccessor<AppDatabase>
    with _$WorkspaceDaoMixin {
  WorkspaceDao(super.db);

  Future<void> create(WorkspacesCompanion workspace) =>
      into(workspaces).insert(workspace);

  Future<List<Workspace>> getAll(String userUuid) => (select(
    workspaces,
  )..where((w) => w.userUuid.equals(userUuid) & w.deletedAt.isNull())).get();
}
