import 'package:drift/drift.dart';
import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/data/local/tables/account_table.dart';
import 'package:efin/data/local/tables/category_table.dart';
import 'package:efin/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_transactions_workspace_id', columns: {#workspaceId})
@TableIndex(name: 'idx_transaction_type', columns: {#type})
@TableIndex(name: 'idx_transactions_account_id', columns: {#accountId})
@TableIndex(name: 'idx_transactions_category_id', columns: {#categoryId})
@TableIndex(name: 'idx_transaction_date', columns: {#date})
@TableIndex(name: 'idx_transaction_counterparty', columns: {#counterparty})
@TableIndex(name: 'idx_transactions_debt_id', columns: {#debtId})
@TableIndex(name: 'idx_transaction_is_excluded_from_stats', columns: {#isExcludedFromStats})
class Transactions extends Table {
  TextColumn     get uuid                 => text()();
  TextColumn     get workspaceId          => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get type                 => textEnum<TransactionType>()();
  IntColumn      get amount               => integer()();
  TextColumn     get currencyCode         => text()();
  TextColumn     get accountId            => text().nullable().references(Accounts, #uuid, onDelete: KeyAction.restrict)();
  TextColumn     get transferAccountId    => text().nullable().references(Accounts, #uuid, onDelete: KeyAction.restrict)();
  TextColumn     get categoryId           => text().nullable().references(Categories, #uuid, onDelete: KeyAction.restrict)();
  DateTimeColumn get date                 => dateTime()();
  TextColumn     get counterparty         => text().nullable()();
  TextColumn     get comment              => text().nullable()();
  TextColumn     get cashbackRuleId       => text().nullable()();
  IntColumn      get cashbackAmount       => integer().nullable()();
  TextColumn     get debtId               => text().nullable()();
  TextColumn     get regularTransactionId => text().nullable()();
  TextColumn     get mediaId              => text().nullable()();
  TextColumn     get refundOfId           => text().nullable().references(Transactions, #uuid, onDelete: KeyAction.cascade)();
  BoolColumn     get isExcludedFromStats  => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt            => dateTime()();
  DateTimeColumn get updatedAt            => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
