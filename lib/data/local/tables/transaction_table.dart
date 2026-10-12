import 'package:drift/drift.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/data/local/tables/account_table.dart';
import 'package:fintuck/data/local/tables/category_table.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';

@TableIndex(name: 'idx_transactions_workspace_uuid', columns: {#workspaceUuid})
@TableIndex(name: 'idx_transaction_type', columns: {#type})
@TableIndex(name: 'idx_transactions_account_uuid', columns: {#accountUuid})
@TableIndex(name: 'idx_transactions_category_uuid', columns: {#categoryUuid})
@TableIndex(name: 'idx_transaction_date', columns: {#date})
@TableIndex(name: 'idx_transaction_counterparty', columns: {#counterparty})
@TableIndex(name: 'idx_transactions_debt_uuid', columns: {#debtUuid})
@TableIndex(name: 'idx_transaction_is_excluded_from_stats', columns: {#isExcludedFromStats})
class Transactions extends Table {
  TextColumn     get uuid                   => text()();
  TextColumn     get workspaceUuid          => text().references(Workspaces, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get type                   => textEnum<TransactionType>()();
  IntColumn      get amount                 => integer()();
  TextColumn     get currencyCode           => text()();
  TextColumn     get accountUuid            => text().nullable().references(Accounts, #uuid, onDelete: KeyAction.restrict)();
  TextColumn     get transferAccountUuid    => text().nullable().references(Accounts, #uuid, onDelete: KeyAction.restrict)();
  TextColumn     get categoryUuid           => text().nullable().references(Categories, #uuid, onDelete: KeyAction.restrict)();
  DateTimeColumn get date                   => dateTime()();
  TextColumn     get counterparty           => text().nullable()();
  TextColumn     get comment                => text().nullable()();
  TextColumn     get cashbackRuleUuid       => text().nullable()();
  IntColumn      get cashbackAmount         => integer().nullable()();
  TextColumn     get debtUuid               => text().nullable()();
  TextColumn     get regularTransactionUuid => text().nullable()();
  TextColumn     get mediaUuid              => text().nullable()();
  TextColumn     get refundOfUuid           => text().nullable().references(Transactions, #uuid, onDelete: KeyAction.cascade)();
  BoolColumn     get isExcludedFromStats    => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt              => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt              => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
