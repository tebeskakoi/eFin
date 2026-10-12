import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/features/transactions/presentation/widgets/transaction_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(transactionsListProvider).when(
      data: (transactions) {
        if (transactions.isFailure) debugPrint(transactions.errorOrNull.toString());
        return TransactionListView(
          transactions: transactions.valueOrNull ?? [],
          onDelete: (tx) => _deleteTransaction(ref, tx),
          showDateDividers: true,
          padding: EdgeInsets.only(
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            top: AppSpacing.s16,
            bottom: AppSpacing.s192
          ),
        );
      },
      error: (error, stackTrace) => SizedBox.shrink(),
      loading: () => SizedBox.shrink(),
    );
  }

  Future<void> _deleteTransaction(WidgetRef ref, Transaction tx) async {
    final repo = ref.read(transactionRepositoryProvider);
    final result = await repo.delete(tx.uuid);
    if (result.isFailure) debugPrint(result.errorOrNull.toString());
  }
}
