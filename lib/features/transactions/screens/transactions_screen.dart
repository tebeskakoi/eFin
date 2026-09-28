import 'package:efin/core/navigation/nav_tab.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/features/transactions/screens/create_transaction_sheet.dart';
import 'package:efin/shared/widgets/app_fab.dart';
import 'package:efin/shared/widgets/bottom_nav_bar.dart';
import 'package:efin/shared/widgets/date_divider.dart';
import 'package:efin/shared/widgets/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    if (lastDate == null || lastDate != date) {
                      items.add(
                        DateDivider(dateTime: date),
                      );
                      lastDate = date;
                    }
                    items.add(
                      TransactionRow(transaction: tx),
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
}