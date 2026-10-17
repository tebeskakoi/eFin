import 'package:drift/drift.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';

@TableIndex(name: 'idx_funds_workspace_uuid', columns: {#workspaceUuid})
class Funds extends Table {
  TextColumn get uuid => text()();
  TextColumn get workspaceUuid =>
      text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get iconCode => text().nullable()();
  IntColumn get distributionPercent => integer().withDefault(
    const Constant(FundConstants.defaultDistributionPercent),
  )();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
