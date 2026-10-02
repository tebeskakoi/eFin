import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:flutter/material.dart';

class FundCard extends StatelessWidget {
  final EnrichedFund fund;
  final void Function(EnrichedFund)? onTap;

  const FundCard({
    super.key,
    required this.fund,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return InkWell(
      onTap: onTap != null ? () => onTap!(fund) : null,
      radius: AppRadii.md,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceDefault,
          borderRadius: AppRadii.mdAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    fund.name,
                    style: AppTypography.textBodySmall,
                  ),
                ),
                Text(
                  '${fund.distributionPercent.format()} %',
                  style: AppTypography.numberCaption.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
            Text(
              '${(fund.balance ?? 0).format()} ₽',
              style: AppTypography.numberLarge
                  .copyWith(color: (fund.balance ?? 0) < 0 ? colors.negative : colors.textPrimary),
            )
          ],
        ),
      )
    );
  }
}
