import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/shared/widgets/date_divider.dart';
import 'package:efin/shared/widgets/swipe_actions_row.dart';
import 'package:efin/shared/widgets/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          transactionsListAsync.when(
            data: (transactions) {
              final items = <Widget>[];
              DateTime? lastDate;

              if (transactions.isFailure) {
                debugPrint('transactionsListProvider err: ${transactions.errorOrNull.toString()}');
              }
              debugPrint('transactionsListProvider: ${transactions.valueOrNull.toString()}');

              for (final tx in transactions.valueOrNull!) {
                debugPrint('transactionsListProvider: ${tx.toString()}');
                final date = DateTime(tx.date.year, tx.date.month, tx.date.day);
                if (lastDate == null || !isSameDay(lastDate, date)) {
                  items.add(DateDivider(dateTime: date));
                  lastDate = date;
                }

                items.add(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                    child: SwipeActionsRow(
                      id: tx.uuid,
                      openIdNotifier: _openIdNotifier,
                      actionSize: 32,
                      actions: [
                        SwipeAction(
                          icon: Icons.delete_rounded,
                          color: AppColors.negative,
                          onTap: () => _deleteTransaction(tx),
                        ),
                      ],
                      child: TransactionRow(enrichedTransaction: tx),
                    ),
                  ),
                );
              }

              final transactionsColumn = Column(
                spacing: AppSpacing.s8,
                children: items,
              );
              return transactionsColumn;
            },
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => const Text('Ошибка загрузки'),
          ),
        ],
      ),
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