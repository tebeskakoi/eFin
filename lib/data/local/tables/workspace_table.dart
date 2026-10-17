import 'package:drift/drift.dart';
import 'package:fintuck/data/local/tables/user_table.dart';
import 'package:fintuck/features/workspaces/domain/workspace_constants.dart';

@TableIndex(name: 'idx_workspaces_user_uuid', columns: {#userUuid})
class Workspaces extends Table {
  TextColumn get uuid => text()();
  TextColumn get ownerUuid => text()();
  TextColumn get userUuid =>
      text().references(Users, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get name => text().nullable()();
  TextColumn get iconCode => text().nullable()();
  TextColumn get currencyCode => text().withDefault(
    const Constant(WorkspaceConstants.defaultCurrencyCode),
  )();
  BoolColumn get allowMembers => boolean().withDefault(
    const Constant(WorkspaceConstants.defaultAllowMembers),
  )();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
