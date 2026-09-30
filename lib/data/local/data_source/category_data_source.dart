import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/category.dart';
import 'package:isar/isar.dart';

base mixin CategoryDataSource on LocalDataSourceBase {
  Future<void> putCategory(Category category) async {
    await init();
    await write(() => isar.categorys.put(category));
  }

  Future<Category?> getCategoryByWorkspaceAndName(String workspaceUuid, String name) async {
    await init();
    return isar.categorys.getByWorkspaceIdName(workspaceUuid, name);
  }

  Future<List<Category>> getCategoriesByWorkspace(String workspaceUuid, {
    int limit = 100,
  }) async {
    await init();
    return isar.categorys.where()
        .workspaceIdEqualToAnyName(workspaceUuid)
        .sortByUpdatedAtDesc().limit(limit)
        .findAll();
  }
}
