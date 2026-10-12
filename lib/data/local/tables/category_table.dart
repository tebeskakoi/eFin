import 'package:drift/drift.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_categories_workspace_name', columns: {#workspaceUuid, #name}, unique: true)
class Categories extends Table {
  TextColumn     get uuid          => text()();
  TextColumn     get workspaceUuid => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get name          => text()();
  TextColumn     get iconCode      => text().nullable()();
  DateTimeColumn get createdAt     => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt     => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
