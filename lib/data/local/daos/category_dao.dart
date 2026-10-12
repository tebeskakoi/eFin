import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/category_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Future<void> create(CategoriesCompanion category) =>
      into(categories).insert(category);

  Future<List<Category>> getByWorkspaceUuid(
    String workspaceUuid, {
    int limit = 100,
    int? offset,
  }) async {
    return await (select(categories)
          ..where((t) => t.workspaceUuid.equals(workspaceUuid))
          ..limit(limit, offset: offset))
        .get();
  }

  Future<List<Category>> getByUuids(List<String> uuids) =>
      (select(categories)..where((t) => t.uuid.isIn(uuids))).get();

  Future<Category?> getByWorkspaceUuidAndName(
    String workspaceUuid,
    String name,
  ) =>
      (select(categories)..where(
            (t) => t.workspaceUuid.equals(workspaceUuid) & t.name.equals(name),
          ))
          .getSingleOrNull();
}
