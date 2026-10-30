import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/features/transactions/data/transaction_repository.dart';
import 'package:fintuck/features/workspaces/data/active_workspace_uuid_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final totalBalanceProvider = StreamProvider<Result<int>>((ref) async* {
  ref.watch(activeWorkspaceUuidProvider);
  final repo = ref.watch(transactionRepositoryProvider);
  yield* repo.watchTotalBalance();
});
