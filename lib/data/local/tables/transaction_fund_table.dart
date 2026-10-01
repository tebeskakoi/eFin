import 'package:drift/drift.dart';
import 'package:efin/data/local/tables/fund_table.dart';
import 'package:efin/data/local/tables/transaction_table.dart';

@TableIndex(name: 'idx_transaction_funds_transaction_id', columns: {#transactionId})
@TableIndex(name: 'idx_transaction_funds_fund_id', columns: {#fundId})
class TransactionFunds extends Table {
  TextColumn     get uuid          => text()();
  TextColumn     get transactionId => text().references(Transactions, #uuid, onDelete: KeyAction.cascade)();
  TextColumn     get fundId        => text().references(Funds, #uuid, onDelete: KeyAction.restrict)();
  IntColumn      get amount        => integer()();
  DateTimeColumn get createdAt     => dateTime()();
  DateTimeColumn get updatedAt     => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
