import 'package:drift/drift.dart';
import 'package:fintuck/data/local/tables/fund_table.dart';
import 'package:fintuck/data/local/tables/transaction_table.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';

@TableIndex(
  name: 'idx_transaction_funds_transaction_uuid',
  columns: {#transactionUuid},
)
@TableIndex(name: 'idx_transaction_funds_fund_uuid', columns: {#fundUuid})
@TableIndex(
  name: 'idx_transaction_funds_workspace_uuid',
  columns: {#workspaceUuid},
)
class TransactionFunds extends Table {
  TextColumn get uuid => text()();
  TextColumn get workspaceUuid =>
      text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get transactionUuid =>
      text().references(Transactions, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get fundUuid =>
      text().references(Funds, #uuid, onDelete: KeyAction.restrict)();
  IntColumn get amount => integer()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
