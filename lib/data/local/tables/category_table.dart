import 'package:drift/drift.dart';
import 'package:efin/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_categories_workspace_name', columns: {#workspaceId, #name}, unique: true)
class Categories extends Table {
  TextColumn     get uuid        => text()();
  TextColumn     get workspaceId => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get name        => text()();
  TextColumn     get iconCode    => text().nullable()();
  DateTimeColumn get createdAt   => dateTime()();
  DateTimeColumn get updatedAt   => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
