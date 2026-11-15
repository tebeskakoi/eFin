import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/features/statistics/data/statistics_repository.dart';
import 'package:fintuck/features/statistics/domain/period_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final monthStatsProvider = StreamProvider.family<Result<PeriodStats>, DateTime>(
  (ref, month) =>
      ref.watch(statisticsRepositoryProvider).watchStatsForMonth(month),
);
