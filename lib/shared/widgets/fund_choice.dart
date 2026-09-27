import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/shared/widgets/fund_influence_card.dart';
import 'package:flutter/material.dart';

class FundChoice extends StatelessWidget {
  final List<Fund> funds;
  final ValueChanged<Fund?> onChoice;
  final Fund? selectedFund;
  final int amount;
  final TransactionType transactionType;

  const FundChoice({
    super.key,
    required this.onChoice,
    required this.transactionType,
    required this.amount,
    this.funds = const [],
    this.selectedFund,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    final sortedFunds = [...funds]..sort(
      (a, b) => a.name.length.compareTo(b.name.length),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s3,
      children: [
        Text(
          "Фонд",
          style: AppTypography.textBodyLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        Wrap(
          spacing: AppSpacing.s1,
          runSpacing: AppSpacing.s1,
          children: [
            if (transactionType == TransactionType.income)
              ChoiceChip(
                label: Text("Все"),
                selected: selectedFund == null,
                onSelected: (_) => onChoice(null),
              ),
            for (final fund in sortedFunds)
              ChoiceChip(
                label: Text("${fund.name} · ${FormatUtils.formatAmount(fund.balance ?? 0)} ₽"),
                selected: selectedFund != null && selectedFund!.uuid == fund.uuid,
                onSelected: (_) => onChoice(fund),
              )
          ],
        ),
        Column(
          spacing: AppSpacing.s1,
          children: [
            if (selectedFund != null && amount != 0)
              FundInfluenceCard(
                fundName: selectedFund!.name,
                transactionType: transactionType,
                influenceAmount: amount,
                influencePercent: 10000
              ),
            if (transactionType == TransactionType.income && selectedFund == null && amount != 0)
              for (final fund in funds)
                if (fund.distributionPercent != 0)
                  FundInfluenceCard(
                    fundName: fund.name,
                    influenceAmount: (amount / 10000 * fund.distributionPercent).round(),
                    influencePercent: fund.distributionPercent,
                    transactionType: transactionType
                  ),
          ],
        ),
      ],
    );
  }
}
