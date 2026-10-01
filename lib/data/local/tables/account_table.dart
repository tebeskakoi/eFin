import 'package:drift/drift.dart';
import 'package:efin/core/enums/account_type.dart';
import 'package:efin/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_accounts_workspace_id', columns: {#workspaceId})
@TableIndex(name: 'idx_accounts_debt_id', columns: {#debtId})
class Accounts extends Table {
  TextColumn     get uuid           => text()();
  TextColumn     get workspaceId    => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get type           => textEnum<AccountType>()();
  TextColumn     get name           => text()();
  TextColumn     get iconCode       => text().nullable()();
  TextColumn     get currencyCode   => text()();
  IntColumn      get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn     get bankName       => text().nullable()();
  TextColumn     get last4Digits    => text().nullable()();
  TextColumn     get debtId         => text().nullable()();
  IntColumn      get cashbackLimit  => integer().nullable()();
  DateTimeColumn get archivedAt     => dateTime().nullable()();
  DateTimeColumn get createdAt      => dateTime()();
  DateTimeColumn get updatedAt      => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
