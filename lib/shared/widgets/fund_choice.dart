import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/shared/widgets/fund_influence_card.dart';
import 'package:flutter/material.dart';

class FundChoice extends StatelessWidget {
  final List<EnrichedFund> funds;
  final ValueChanged<Fund?> onChoice;
  final Fund? selectedFund;
  final int amount;
  final TransactionType transactionType;
  final VoidCallback onTapDistributeFunds;
  final List<Fund> destributionFunds;

  const FundChoice({
    super.key,
    required this.onChoice,
    required this.transactionType,
    required this.amount,
    required this.onTapDistributeFunds,
    this.funds = const [],
    this.selectedFund,
    this.destributionFunds = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    final sortedFunds = [...funds]..sort(
      (a, b) => a.name.length.compareTo(b.name.length),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Фонд",
          style: AppTypography.textBodyLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        if (destributionFunds.isEmpty)
          Wrap(
            spacing: AppSpacing.s4,
            runSpacing: AppSpacing.s4,
            children: [
              if (transactionType == TransactionType.income)
                ChoiceChip(
                  label: Text("Все"),
                  selected: selectedFund == null,
                  onSelected: (_) => onChoice(null),
                ),
              for (final fund in sortedFunds)
                ChoiceChip(
                  label: Text(
                    "${fund.name} · ${(fund.balance ?? 0).format()} ₽",
                    style: AppTypography.textCaption.copyWith(
                      color: (fund.balance ?? 0) < 0 && (selectedFund == null || selectedFund!.uuid != fund.uuid) ? colors.background : colors.textPrimary
                    ),
                  ),
                  selected: selectedFund != null && selectedFund!.uuid == fund.uuid,
                  onSelected: (_) => onChoice(fund),
                  color: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return colors.primary;
                    }
                    return (fund.balance ?? 0) < 0 ? colors.negative : colors.surfaceAction;
                  }),
                )
            ],
          ),
        if (destributionFunds.isEmpty) const SizedBox(height: AppSpacing.s12),
        Column(
          spacing: AppSpacing.s4,
          children: [
            if (selectedFund != null && amount != 0 && destributionFunds.isEmpty)
              FundInfluenceCard(
                key: ValueKey('selected-${selectedFund!.uuid}'),
                fundName: selectedFund!.name,
                transactionType: transactionType,
                influenceAmount: amount,
                influencePercent: 10000
              ),
            if (transactionType == TransactionType.income && selectedFund == null && amount != 0 && destributionFunds.isEmpty)
              for (final fund in funds)
                if (fund.distributionPercent != 0)
                  FundInfluenceCard(
                    key: ValueKey('fund-${fund.uuid}'),
                    fundName: fund.name,
                    influenceAmount: (amount / 10000 * fund.distributionPercent).round(),
                    influencePercent: fund.distributionPercent,
                    transactionType: transactionType
                  ),
            if (destributionFunds.isNotEmpty)
              for (final fund in destributionFunds)
                if (fund.distributionPercent != 0)
                  FundInfluenceCard(
                    key: ValueKey('fundd-${fund.uuid}'),
                    fundName: fund.name,
                    influenceAmount: (amount / 10000 * fund.distributionPercent).round(),
                    influencePercent: fund.distributionPercent,
                    transactionType: transactionType
                  ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        TextButton(
          onPressed: onTapDistributeFunds,
          child: Text("Распределить по фондам"),
        )
      ],
    );
  }
}
