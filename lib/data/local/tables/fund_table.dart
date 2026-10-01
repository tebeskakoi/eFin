import 'package:drift/drift.dart';
import 'package:efin/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_funds_workspace_id', columns: {#workspaceId})
class Funds extends Table {
  TextColumn     get uuid                => text()();
  TextColumn     get workspaceId         => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get name                => text()();
  TextColumn     get description         => text().nullable()();
  TextColumn     get iconCode            => text().nullable()();
  IntColumn      get distributionPercent => integer().withDefault(const Constant(0))();
  DateTimeColumn get archivedAt          => dateTime().nullable()();
  DateTimeColumn get createdAt           => dateTime()();
  DateTimeColumn get updatedAt           => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
