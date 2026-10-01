import 'package:efin/data/enricheds/enriched_transaction.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsListProvider = FutureProvider<List<EnrichedTransaction>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.get(limit: 9999999);

  return result.getOrElse((_) => []);
});