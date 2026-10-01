import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/category_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<void> createCategory(CategoriesCompanion category) async {
    await into(categories).insert(category);
  }

  Future<Category?> getCategoryByWorkspaceAndName(String workspaceUuid, String name) async {
    return (select(categories)..where((t) =>
        t.workspaceId.equals(workspaceUuid) & t.name.equals(name))).getSingleOrNull();
  }

  Future<List<Category>> getCategoriesByWorkspace(String workspaceUuid) async {
    return (select(categories)..where((t) => t.workspaceId.equals(workspaceUuid))).get();
  }
}
