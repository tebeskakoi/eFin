import 'package:efin/core/navigation/nav_tab.dart';
import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/features/transactions/screens/create_transaction_sheet.dart';
import 'package:efin/shared/widgets/app_fab.dart';
import 'package:efin/shared/widgets/bottom_nav_bar.dart';
import 'package:efin/shared/widgets/date_divider.dart';
import 'package:efin/shared/widgets/swipe_actions_row.dart';
import 'package:efin/shared/widgets/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(title: const Text('Операции')),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            top: AppSpacing.s2,
            bottom: AppSpacing.s16 * 3
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s2,
            children: [
              transactionsListAsync.when(
                data: (transactions) {
                  final items = <Widget>[];
                  DateTime? lastDate;

                  for (final tx in transactions) {
                    final date = DateTime(tx.date.year, tx.date.month, tx.date.day);
                    if (lastDate == null || !isSameDay(lastDate, date)) {
                      items.add(DateDivider(dateTime: date));
                      lastDate = date;
                    }

                    items.add(
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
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
                          child: TransactionRow(transaction: tx),
                        ),
                      ),
                    );
                  }

                  final transactionsColumn = Column(
                    spacing: AppSpacing.s2,
                    children: items,
                  );
                  return transactionsColumn;
                },
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => const Text('Ошибка загрузки'),
              ),
            ],
          ),
        ),
        floatingActionButton: AppFab(
          icon: Icons.add_rounded,
          onTap: () => _showCreateTransactionSheet(context),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.s8,
            left: AppSpacing.s4,
            right: AppSpacing.s4,
          ),
          child: BottomNavBar(
            currentTab: NavTab.transactions,
            onTabSelected: (tab) {
              context.go(tab.path);
            },
          ),
        ),
      ),
    );
  }

  void _showCreateTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const CreateTransactionSheet(),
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