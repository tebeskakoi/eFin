import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/transaction_fund_table.dart';

part 'transaction_fund_dao.g.dart';

@DriftAccessor(tables: [TransactionFunds])
class TransactionFundDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionFundDaoMixin {
  TransactionFundDao(super.db);

  Future<TransactionFund?> get(String uuid) => (select(
    transactionFunds,
  )..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

  Future<List<TransactionFund>> getByWorkspaceUuid(String workspaceUuid) =>
      (select(
        transactionFunds,
      )..where((t) => t.workspaceUuid.equals(workspaceUuid))).get();

  Future<List<TransactionFund>> getByFundUuids(List<String> fundUuids) =>
      (select(transactionFunds)..where(
            (tf) =>
                (fundUuids.isEmpty
                    ? const Constant(false)
                    : tf.fundUuid.isIn(fundUuids)) &
                tf.deletedAt.isNull(),
          ))
          .get();

  Stream<List<TransactionFund>> watchByFundUuids(List<String> fundUuids) =>
      (select(transactionFunds)..where(
            (t) =>
                (fundUuids.isEmpty
                    ? const Constant(false)
                    : t.fundUuid.isIn(fundUuids)) &
                t.deletedAt.isNull(),
          ))
          .watch();

  Future<List<TransactionFund>> getByTransactionUuids(
    List<String> transactionUuids,
  ) async {
    if (transactionUuids.isEmpty) return [];

    return await (select(transactionFunds)..where(
          (t) =>
              t.transactionUuid.isIn(transactionUuids) & t.deletedAt.isNull(),
        ))
        .get();
  }

  Future<void> applySyncChange(TransactionFundsCompanion remote) async {
    final uuid = remote.uuid.value;

    final local = await get(uuid);
    if (local == null) {
      await into(transactionFunds).insert(remote);
      return;
    }
    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(
      transactionFunds,
    )..where((t) => t.uuid.equals(uuid))).write(remote);
  }
}
