import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/workspace.dart';
import 'package:isar/isar.dart';

base mixin WorkspaceDataSource on LocalDataSourceBase {
  Future<void> putWorkspace(Workspace workspace) async {
    await init();
    await write(() => isar.workspaces.put(workspace));
  }

  Future<bool> hasWorkspaceByUuid(String uuid) async {
    await init();
    return isar.workspaces.where().uuidEqualTo(uuid).isNotEmpty();
  }
}
