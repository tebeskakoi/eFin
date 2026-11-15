import 'package:drift/drift.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/transaction_table.dart';

part 'statistics_dao.g.dart';

@DriftAccessor(tables: [Transactions])
class StatisticsDao extends DatabaseAccessor<AppDatabase>
    with _$StatisticsDaoMixin {
  StatisticsDao(super.db);

  Stream<({int income, int expense})> watchStatsForPeriod(
    String workspaceUuid,
    DateTime start,
    DateTime end,
  ) {
    final query = selectOnly(transactions)
      ..addColumns([transactions.type, transactions.amount.sum()])
      ..where(
        transactions.workspaceUuid.equals(workspaceUuid) &
            transactions.date.isBiggerOrEqualValue(start) &
            transactions.date.isSmallerThanValue(end) &
            transactions.isExcludedFromStats.equals(false) &
            transactions.deletedAt.isNull(),
      )
      ..groupBy([transactions.type]);

    return query.watch().map((rows) {
      int income = 0;
      int expense = 0;
      for (final row in rows) {
        final type = row.read(transactions.type);
        final sum = row.read(transactions.amount.sum()) ?? 0;
        if (type == TransactionType.income.name) income = sum;
        if (type == TransactionType.expense.name) expense = sum;
      }
      return (income: income, expense: expense);
    });
  }
}
