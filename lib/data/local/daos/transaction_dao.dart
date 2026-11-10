import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/transaction_fund_table.dart';
import 'package:fintuck/data/local/tables/transaction_table.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions, TransactionFunds])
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

  Future<Transaction?> get(String uuid) => (select(
    transactions,
  )..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

  Future<List<Transaction>> getByWorkspaceUuid(String workspaceUuid) => (select(
    transactions,
  )..where((t) => t.workspaceUuid.equals(workspaceUuid))).get();

  Stream<List<Transaction>> watchRecentByWorkspaceUuid(
    String workspaceUuid, {
    int limit = 100,
    int? offset,
  }) {
    return (select(transactions)
          ..where(
            (t) => t.workspaceUuid.equals(workspaceUuid) & t.deletedAt.isNull(),
          )
          ..orderBy([
            (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.uuid, mode: OrderingMode.desc),
          ])
          ..limit(limit, offset: offset))
        .watch();
  }

  Stream<List<Transaction>> watchByWorkspaceUuid(String workspaceUuid) {
    return (select(transactions)..where(
          (t) => t.workspaceUuid.equals(workspaceUuid) & t.deletedAt.isNull(),
        ))
        .watch();
  }

  Stream<List<Transaction>> watchByAccountUuids(List<String> accountUuids) =>
      (select(transactions)..where(
            (t) =>
                (accountUuids.isEmpty
                    ? const Constant(false)
                    : t.accountUuid.isIn(accountUuids)) &
                t.deletedAt.isNull(),
          ))
          .watch();

  Future<bool> existsByWorkspaceAndUuid(
    String workspaceUuid,
    String uuid,
  ) async {
    return (await (select(transactions)
              ..where(
                (t) =>
                    t.uuid.equals(uuid) &
                    t.workspaceUuid.equals(workspaceUuid) &
                    t.deletedAt.isNull(),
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
        TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        where: (t) => t.uuid.equals(uuid),
      );

      b.update(
        transactionFunds,
        TransactionFundsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        where: (t) => t.transactionUuid.equals(uuid),
      );
    });
  }

  Future<void> applySyncChange(TransactionsCompanion remote) async {
    final uuid = remote.uuid.value;

    final local = await get(uuid);
    if (local == null) {
      await into(transactions).insert(remote);
      return;
    }
    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(
      transactions,
    )..where((t) => t.uuid.equals(uuid))).write(remote);
  }
}
