import 'package:efin/core/result/result.dart';
import 'package:efin/data/local/models/enriched_fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fundsListProvider = StreamProvider<Result<List<EnrichedFund>>>((ref) async* {
  final repo = ref.watch(fundRepositoryProvider);
  yield* repo.watchAll(includeBalance: true);
});
