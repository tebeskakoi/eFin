import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/category_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<void> create(CategoriesCompanion category) => into(categories).insert(category);

  Future<List<Category>> getByWorkspaceUuid(String workspaceUuid) =>
      (select(categories)..where((t) => t.workspaceUuid.equals(workspaceUuid))).get();

  Future<Category?> getByWorkspaceUuidAndName(String workspaceUuid, String name) =>
      (select(categories)..where((t) =>
          t.workspaceUuid.equals(workspaceUuid) & t.name.equals(name))).getSingleOrNull();
}
