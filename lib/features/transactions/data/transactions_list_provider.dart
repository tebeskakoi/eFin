import 'package:efin/core/result.dart';
import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsListProvider = FutureProvider<List<Transaction>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.get(limit: null, enrinch: TransactionEnrich.full);

  return switch (result) {
    Success(value: final transactions) => transactions,
    Failure() => [],
  };
});