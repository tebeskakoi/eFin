import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:flutter/material.dart';

class FundChoice extends StatelessWidget {
  final List<Fund> funds;
  final ValueChanged<String> onChoice;
  final String? uuidSelectedFund;

  const FundChoice({
    super.key,
    required this.onChoice,
    this.funds = const [],
    this.uuidSelectedFund,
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
            for (final fund in sortedFunds)
              ChoiceChip(
                label: Text("${fund.name} · ${FormatUtils.formatAmount(fund.balance ?? 0)} ₽"),
                selected: uuidSelectedFund == fund.uuid,
                onSelected: (_) => onChoice(fund.uuid),
              )
          ],
        )
      ],
    );
  }
}
