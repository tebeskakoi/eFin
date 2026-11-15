import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/statistics_dao.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/statistics/domain/period_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StatisticsRepository extends BaseRepository {
  StatisticsRepository(super._appStateDao, this._statisticsDao);

  final StatisticsDao _statisticsDao;

  Stream<Result<PeriodStats>> watchStatsForMonth(DateTime month) async* {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) {
      yield Failure(wsResult.errorOrNull!);
      return;
    }
    final ws = wsResult.valueOrNull!;

    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    yield* _statisticsDao.watchStatsForPeriod(ws.uuid, start, end).map((data) {
      return Success(PeriodStats(income: data.income, expense: data.expense));
    });
  }
}

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepository(
    ref.read(appStateDaoProvider),
    ref.read(statisticsDaoProvider),
  );
});
