import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/funds/presentation/widgets/fund_influence_card.dart';
import 'package:fintuck/shared/widgets/base/app_chip.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class FundChoice extends StatelessWidget {
  static const _fullPercent = 10000;

  const FundChoice({
    super.key,
    required this.transactionType,
    required this.amount,
    required this.onChoice,
    required this.onTapDistributeFunds,
    this.funds = const [],
    this.selectedFund,
    this.distributionFunds = const {},
  });

  final TransactionType transactionType;
  final int amount;
  final ValueChanged<Fund?> onChoice;
  final VoidCallback onTapDistributeFunds;
  final List<EnrichedFund> funds;
  final Fund? selectedFund;
  final Map<String, int> distributionFunds;

  @override
  Widget build(BuildContext context) {
    final selected = selectedFund;
    final isDistribution = distributionFunds.isNotEmpty;
    final showInfluence = amount != 0;

    final sortedFunds = [...funds]
      ..sort(
        (a, b) =>
            (a.name.length + NumberFormatting.format(a.balance ?? 0).length)
                .compareTo(
                  b.name.length +
                      NumberFormatting.format(b.balance ?? 0).length,
                ),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          context.l10n.fundChoiceLabel,
          style: AppTypography.textBodyLargeBold,
        ),
        const SizedBox(height: AppSpacing.s12),
        if (!isDistribution) ...[
          Wrap(
            spacing: AppSpacing.s4,
            runSpacing: AppSpacing.s4,
            children: [
              if (transactionType == TransactionType.income)
                AppChip(
                  context.l10n.fundChoiceAllLabel,
                  onSelected: (_) => onChoice(null),
                  selected: selected == null,
                ),
              for (final fund in sortedFunds)
                AppChip(
                  '${fund.name} · ${NumberFormatting.format(fund.balance ?? 0)} ₽',
                  onSelected: (_) => onChoice(fund),
                  selected: selected != null && selected.uuid == fund.uuid,
                  customColor: (fund.balance ?? 0) < 0
                      ? context.colors.negative
                      : context.colors.surfaceAction,
                  labelColor: _chipLabelColor(fund, selected, context.colors),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
        if (showInfluence) ...[
          const SizedBox(height: AppSpacing.s12),
          Column(
            spacing: AppSpacing.s4,
            children: _buildInfluenceCards(selected),
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
        TextButton(
          onPressed: onTapDistributeFunds,
          child: AppText(
            context.l10n.fundChoiceDistributeButton,
            style: AppTypography.buttonSmall,
          ),
        ),
      ],
    );
  }

  Color _chipLabelColor(
    EnrichedFund fund,
    Fund? selected,
    AppCustomColors colors,
  ) {
    final isNegative = (fund.balance ?? 0) < 0;
    final isUnselected = selected == null || selected.uuid != fund.uuid;
    if (selected != null && selected.uuid == fund.uuid) return colors.onPrimary;
    return isNegative && isUnselected ? colors.onNegative : colors.textPrimary;
  }

  List<Widget> _buildInfluenceCards(Fund? selected) {
    if (distributionFunds.isNotEmpty) {
      return [
        for (final fund in distributionFunds.entries)
          if (fund.value != 0)
            FundInfluenceCard(
              key: ValueKey('dist-${fund.key}'),
              fundName: funds.where((f) => f.uuid == fund.key).first.name,
              influenceAmount: (amount / _fullPercent * fund.value).round(),
              influencePercent: fund.value,
              transactionType: transactionType,
            ),
      ];
    }

    if (selected != null) {
      return [
        FundInfluenceCard(
          key: ValueKey('selected-${selected.uuid}'),
          fundName: selected.name,
          influenceAmount: amount,
          influencePercent: _fullPercent,
          transactionType: transactionType,
        ),
      ];
    }

    if (transactionType == TransactionType.income) {
      return [
        for (final fund in funds)
          if (fund.distributionPercent != 0)
            FundInfluenceCard(
              key: ValueKey('fund-${fund.uuid}'),
              fundName: fund.name,
              influenceAmount:
                  (amount / _fullPercent * fund.distributionPercent).round(),
              influencePercent: fund.distributionPercent,
              transactionType: transactionType,
            ),
      ];
    }

    return const [];
  }
}
