import 'package:efin/core/result.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fundsListProvider = FutureProvider<List<Fund>>((ref) async {
  final repo = ref.watch(fundRepositoryProvider);
  final result = await repo.get(includeBalance: true);

  return switch (result) {
    Success(value: final fundsList) => fundsList,
    Failure() => [],
  };
});