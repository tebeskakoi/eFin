import 'dart:math';

import 'package:efin/core/navigation/nav_tab.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/features/funds/data/funds_list_provider.dart';
import 'package:efin/features/transactions/screens/create_transaction_sheet.dart';
import 'package:efin/shared/widgets/app_fab.dart';
import 'package:efin/shared/widgets/bottom_nav_bar.dart';
import 'package:efin/shared/widgets/fund_card.dart';
import 'package:efin/shared/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'create_fund_sheet.dart';

class FundsScreen extends ConsumerStatefulWidget {
  const FundsScreen({super.key});

  @override
  ConsumerState<FundsScreen> createState() => _FundsScreenState();
}

class _FundsScreenState extends ConsumerState<FundsScreen> {
  @override
  Widget build(BuildContext context) {
    final fundsListAsync = ref.watch(fundsListProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(title: const Text('Фонды')),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            top: AppSpacing.s2,
            bottom: AppSpacing.s16 * 3
          ),
          child: Column(
            spacing: AppSpacing.s2,
            children: [
              SectionHeader(
                label: "Активные фонды",
                actions: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: InkWell(
                      onTap: _showCreateFundSheet,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      child: Center(
                        child: IconButton(
                          onPressed: _showCreateFundSheet,
                          icon: Icon(Icons.add_rounded),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              fundsListAsync.when(
                data: (funds) {
                  funds.sort((a, b) => b.distributionPercent.compareTo(a.distributionPercent));

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = AppSpacing.s2;
                      final fullWidth = constraints.maxWidth;
                      final halfWidth = (fullWidth - gap) / 2;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final fund in funds)
                            SizedBox(
                              width: _neededCardWidth(context, fund) > halfWidth
                                  ? fullWidth
                                  : halfWidth,
                              child: FundCard(fund: fund),
                            ),
                        ],
                      );
                    },
                  );
                },
                error: (e, _) => const Text('Ошибка загрузки'),
                loading: () => const CircularProgressIndicator(),
              )
            ],
          ),
        ),
        floatingActionButton: AppFab(
          icon: Icons.add_rounded,
          onTap: _showCreateTransactionSheet,
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.s8,
            left: AppSpacing.s4,
            right: AppSpacing.s4,
          ),
          child: BottomNavBar(
            currentTab: NavTab.funds,
            onTabSelected: (tab) {
              context.go(tab.path);
            },
          ),
        ),
      ),
    );
  }

  void _showCreateFundSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const CreateFundSheet(),
    );
  }

  void _showCreateTransactionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const CreateTransactionSheet(),
    );
  }

  double _neededCardWidth(BuildContext context, Fund fund) {
    final scaler = MediaQuery.textScalerOf(context);

    final namePainter = TextPainter(
      text: TextSpan(text: fund.name, style: AppTypography.textBodySmall),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();

    final percentPainter = TextPainter(
      text: TextSpan(
        text: '${ScaledDecimal.format(fund.distributionPercent)} %',
        style: AppTypography.numberCaption,
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();

    final balancePainter = TextPainter(
      text: TextSpan(
        text: '${FormatUtils.formatAmount(fund.balance ?? 0)} ₽',
        style: AppTypography.numberLarge,
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();

    // горизонтальные паддинги карточки (s4 с двух сторон) + зазор между именем и процентом
    return max(namePainter.width +
        percentPainter.width +
        AppSpacing.s4 * 2 +
        AppSpacing.s2,
        balancePainter.width + AppSpacing.s4 * 3);
  }
}
