import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fundsListProvider = FutureProvider<List<EnrichedFund>>((ref) async {
  final repo = ref.watch(fundRepositoryProvider);
  final result = await repo.get(includeBalance: true);

  return result.getOrElse((_) => []);
});
