import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/transaction_fund_table.dart';

part 'transaction_fund_dao.g.dart';

@DriftAccessor(tables: [TransactionFunds])
class TransactionFundDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionFundDaoMixin {
  TransactionFundDao(super.db);

  Future<List<TransactionFund>> getByFundUuids(List<String> fundUuids) async {
    if (fundUuids.isEmpty) return [];

    return await (select(
      transactionFunds,
    )..where((t) => t.fundUuid.isIn(fundUuids) & t.deletedAt.isNull())).get();
  }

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
}
