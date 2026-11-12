import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/features/transactions/data/transaction_repository.dart';
import 'package:fintuck/features/workspaces/data/active_workspace_uuid_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsListProvider =
    StreamProvider<Result<List<EnrichedTransaction>>>((ref) async* {
      ref.watch(activeWorkspaceUuidProvider);
      final repo = ref.watch(transactionRepositoryProvider);
      yield* repo.watchAll(
        limit: 9999999999999,
        fields: [
          TransactionField.categoryName,
          TransactionField.fundsName,
          TransactionField.account,
        ],
      );
    });
