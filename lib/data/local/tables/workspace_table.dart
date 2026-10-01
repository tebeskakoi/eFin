import 'package:drift/drift.dart';
import 'package:efin/data/local/tables/user_table.dart';

@TableIndex(name: 'idx_workspaces_owber_id', columns: {#ownerId})
class Workspaces extends Table {
  TextColumn     get uuid         => text()();
  TextColumn     get ownerId      => text().references(Users, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get name         => text()();
  TextColumn     get iconCode     => text().nullable()();
  TextColumn     get currencyCode => text().withDefault(const Constant('RUB'))();
  BoolColumn     get allowMembers => boolean().withDefault(const Constant(true))();
  DateTimeColumn get archivedAt   => dateTime().nullable()();
  DateTimeColumn get createdAt    => dateTime()();
  DateTimeColumn get updatedAt    => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
