import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/transaction_fund_table.dart';
import 'package:efin/data/local/tables/transaction_table.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, TransactionFunds])
class TransactionDao extends DatabaseAccessor<AppDatabase> with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Future<void> createWithFunds(
    TransactionsCompanion transaction,
    List<TransactionFundsCompanion> transactionFundsList,
  ) async {
    await batch((b) {
      b.insert(transactions, transaction);
      b.insertAll(transactionFunds, transactionFundsList);
    });
  }

  Future<List<Transaction>> getRecentByWorkspaceUuid(String workspaceUuid, {
    int limit = 100,
    int? offset
  }) {
    return (select(transactions)
        ..where((t) => t.workspaceUuid.equals(workspaceUuid))
        ..orderBy([
          (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.uuid, mode: OrderingMode.desc),
        ])
        ..limit(limit, offset: offset))
        .get();
  }

  Future<void> deleteByUuid(String uuid) => (delete(transactions)..where((t) => t.uuid.equals(uuid))).go();
}
