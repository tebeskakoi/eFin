import 'package:efin/core/result/result.dart';
import 'package:efin/data/local/models/enriched_transaction.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsListProvider = StreamProvider<Result<List<EnrichedTransaction>>>((ref) async* {
  final repo = ref.watch(transactionRepositoryProvider);
  yield* repo.watchAll(limit: 9999999999999, fields: [TransactionField.categoryName, TransactionField.fundsName]);
});
