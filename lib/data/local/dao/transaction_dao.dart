import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/transaction_fund_table.dart';
import 'package:efin/data/local/tables/transaction_table.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, TransactionFunds])
class TransactionDao extends DatabaseAccessor<AppDatabase> with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Future<void> createTransactionWithFunds(
    TransactionsCompanion transaction,
    List<TransactionFundsCompanion> newTransactionFunds,
  ) async {
    batch((b) {
      b.insert(transactions, transaction);
      b.insertAll(transactionFunds, newTransactionFunds);
    });
  }

  Future<List<Transaction>> getTransactionsByWorkspace(
    String workspaceUuid, {
    int limit = 100,
    int? offset
  }) async {
    return (select(transactions)..where((t) => t.workspaceId.equals(workspaceUuid))..limit(limit, offset: offset)).get();
  }

  Future<List<TransactionFund>> getTransactionFundsByFunds(
    List<String> fundUuids
  ) async {
    return (select(transactionFunds)..where((t) => t.uuid.isIn(fundUuids))).get();
  }

  Future<List<TransactionFund>> getTransactionFundsByTransactions(List<String> transactionUuids) async {
    return (select(transactionFunds)..where((t) => t.transactionId.isIn(transactionUuids))).get();
  }

  Future<int> deleteTransaction(String uuid) async {
    return (delete(transactions)..where((t) => t.uuid.equals(uuid))).go();
  }
}
