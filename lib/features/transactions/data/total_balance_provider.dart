import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final totalBalanceProvider = StreamProvider<Result<int>>((ref) async* {
  final repo = ref.watch(transactionRepositoryProvider);
  yield* repo.watchTotalBalance();
});
