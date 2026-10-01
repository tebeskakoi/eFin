import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/transaction_fund_table.dart';

part 'transaction_fund_dao.g.dart';

@DriftAccessor(tables: [TransactionFunds])
class TransactionFundDao extends DatabaseAccessor<AppDatabase> with _$TransactionFundDaoMixin {
  TransactionFundDao(super.db);

  Future<List<TransactionFund>> getByFundUuids(List<String> fundUuids) async {
    if (fundUuids.isEmpty) return [];

    return await (select(transactionFunds)..where((t) =>
        t.fundUuid.isIn(fundUuids))).get();
  }

  Future<List<TransactionFund>> getByTransactionUuids(List<String> transactionUuids) async {
    if (transactionUuids.isEmpty) return [];

    return await (select(transactionFunds)..where((t) =>
        t.transactionUuid.isIn(transactionUuids))).get();
  }
}
