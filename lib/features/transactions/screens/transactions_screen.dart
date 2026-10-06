import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/features/transactions/widgets/transaction_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _openIdNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _openIdNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsListAsync = ref.watch(transactionsListProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.s4,
        right: AppSpacing.s4,
        top: AppSpacing.s8,
        bottom: AppSpacing.s16 * 3
      ),
      child: transactionsListAsync.when(
        data: (data) => TransactionListView(transactions: data.valueOrNull ?? [], onDelete: _deleteTransaction, showDateDividers: true,),
        error: (error, stackTrace) => SizedBox.shrink(),
        loading: () => SizedBox.shrink(),
      )
      
    );
  }

  Future<void> _deleteTransaction(Transaction tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить операцию?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(transactionRepositoryProvider).delete(tx.uuid);
    ref.invalidate(transactionsListProvider);
    ref.invalidate(totalBalanceProvider);
  }
}