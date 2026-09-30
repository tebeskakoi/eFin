import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/enrichment/transaction_enrich.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsListProvider = FutureProvider<List<Transaction>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.get(limit: null, enrinch: TransactionEnrich.full);

  return result.getOrElse((_) => []);
});