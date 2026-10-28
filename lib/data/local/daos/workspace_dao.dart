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

  Future<Workspace?> get(String uuid) =>
      (select(workspaces)..where((g) => g.uuid.equals(uuid))).getSingleOrNull();

  Future<List<Workspace>> getByUserUuid(String userUuid) =>
      (select(workspaces)..where((g) => g.userUuid.equals(userUuid))).get();

  Future<void> applySyncChange(WorkspacesCompanion remote) async {
    final uuid = remote.uuid.value;

    final local = await get(uuid);
    if (local == null) return;
    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(workspaces)..where((t) => t.uuid.equals(uuid))).write(remote);
  }
}
