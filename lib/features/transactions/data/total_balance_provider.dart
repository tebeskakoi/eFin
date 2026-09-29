import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final totalBalanceProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.getTotalBalance();

  return result.getOrElse((_) => 0);
});