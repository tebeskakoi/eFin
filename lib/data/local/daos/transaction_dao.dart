import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/category_table.dart';
import 'package:fintuck/data/local/tables/transaction_fund_table.dart';
import 'package:fintuck/data/local/tables/transaction_table.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, TransactionFunds, Categories])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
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

  Future<void> createWithFundsAndCategory(
    TransactionsCompanion transaction,
    List<TransactionFundsCompanion> transactionFundsList,
    CategoriesCompanion category,
  ) async {
    await batch((b) {
      b.insert(categories, category);
      b.insert(transactions, transaction);
      b.insertAll(transactionFunds, transactionFundsList);
    });
  }

  Future<List<Transaction>> getRecentByWorkspaceUuid(
    String workspaceUuid, {
    int limit = 100,
    int? offset,
  }) {
    return (select(transactions)
          ..where((t) => t.workspaceUuid.equals(workspaceUuid))
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.uuid, mode: OrderingMode.desc),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<Transaction>> watchRecentByWorkspaceUuid(
    String workspaceUuid, {
    int limit = 100,
    int? offset,
  }) {
    return (select(transactions)
          ..where((t) => t.workspaceUuid.equals(workspaceUuid))
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.uuid, mode: OrderingMode.desc),
          ])
          ..limit(limit, offset: offset))
        .watch();
  }

  Stream<List<Transaction>> watchAllByWorkspaceUuid(String workspaceUuid) {
    return (select(
      transactions,
    )..where((t) => t.workspaceUuid.equals(workspaceUuid))).watch();
  }

  Future<bool> existsByWorkspaceAndUuid(
    String workspaceUuid,
    String uuid,
  ) async {
    return (await (select(transactions)
              ..where(
                (t) =>
                    t.uuid.equals(uuid) & t.workspaceUuid.equals(workspaceUuid),
              )
              ..limit(1))
            .get())
        .isNotEmpty;
  }

  Future<void> softDeleteByUuid(String uuid) async {
    final now = DateTime.now();

    await batch((b) {
      b.update(
        transactions,
        TransactionsCompanion(deletedAt: Value(now)),
        where: (t) => t.uuid.equals(uuid),
      );

      b.update(
        transactionFunds,
        TransactionFundsCompanion(deletedAt: Value(now)),
        where: (t) => t.transactionUuid.equals(uuid),
      );
    });
  }
}
