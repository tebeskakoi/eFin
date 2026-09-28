import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:flutter/material.dart';

class FundCard extends StatelessWidget {
  final Fund fund;
  final void Function(Fund)? onTap;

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
          vertical: AppSpacing.s3,
          horizontal: AppSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: colors.bgBlocks,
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
                  '${ScaledDecimal.format(fund.distributionPercent)} %',
                  style: AppTypography.numberCaption.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
            Text(
              '${FormatUtils.formatAmount(fund.balance ?? 0)} ₽',
              style: AppTypography.numberLarge
                  .copyWith(color: (fund.balance ?? 0) < 0 ? colors.negative : colors.textPrimary),
            )
          ],
        ),
      )
    );
  }
}
