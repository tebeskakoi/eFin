import 'package:efin/core/navigation/nav_tab.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/features/transactions/screens/create_transaction_sheet.dart';
import 'package:efin/shared/widgets/app_fab.dart';
import 'package:efin/shared/widgets/bottom_nav_bar.dart';
import 'package:efin/shared/widgets/section_header.dart';
import 'package:efin/shared/widgets/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(totalBalanceProvider);
    final transactionsListAsync = ref.watch(transactionsListProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(title: const Text('Главная')),
        extendBodyBehindAppBar: true,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 232,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFD600),
                      Color(0xFFFFD600),
                      Color(0xFFFFAB3D),
                    ],
                    stops: [0.0, 0.55, 1.0],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadii.lg)),
                ),
                padding: EdgeInsets.only(left: AppSpacing.s4, right: AppSpacing.s4, bottom: AppSpacing.s8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Общий баланс",
                      style: AppTypography.overline,
                    ),
                    balanceAsync.when(
                      data: (value) =>
                          Text(
                            '${FormatUtils.formatAmount(value)} ₽',
                            style: AppTypography.numberDisplay),
                      loading: () => const CircularProgressIndicator(),
                      error: (e, _) => const Text('Ошибка загрузки'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: AppSpacing.s4,
                  right: AppSpacing.s4,
                  bottom: AppSpacing.s16 * 3,
                  top: AppSpacing.s4,
                ),
                child: Column(
                  children: [
                    SectionHeader(
                      label: "Последние операции",
                      actions: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: InkWell(
                            onTap: () => context.go('/transactions'),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Icon(Icons.east_rounded)
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s1),
                    transactionsListAsync.when(
                      data: (transactions) {
                        final items = <Widget>[];

                        for (final tx in transactions) {
                          items.add(TransactionRow(transaction: tx));
                          if (items.length == 5) break;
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
                  ]
                ),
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
            currentTab: NavTab.home,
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