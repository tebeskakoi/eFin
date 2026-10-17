import 'package:drift/drift.dart';
import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';

@TableIndex(name: 'idx_accounts_workspace_uuid', columns: {#workspaceUuid})
@TableIndex(name: 'idx_accounts_debt_uuid', columns: {#debtUuid})
class Accounts extends Table {
  TextColumn get uuid => text()();
  TextColumn get workspaceUuid =>
      text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get name => text().nullable()();
  TextColumn get iconCode => text().nullable()();
  TextColumn get currencyCode => text()();
  IntColumn get initialBalance => integer().withDefault(
    const Constant(AccountConstants.defaultInitialBalance),
  )();
  TextColumn get bankName => text().nullable()();
  TextColumn get last4Digits => text().nullable()();
  TextColumn get debtUuid => text().nullable()();
  IntColumn get cashbackLimit => integer().nullable()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
