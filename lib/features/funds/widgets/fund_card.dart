import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class FundCard extends StatelessWidget {
  const FundCard(
    this.fund, {
    super.key,
    required this.onTap,
  });

  final EnrichedFund fund;
  final void Function(EnrichedFund) onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final balance = fund.balance ?? 0;

    return InkWell(
      onTap: () => onTap(fund),
      customBorder: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s16,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceDefault,
          borderRadius: AppRadii.mdAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: AppSpacing.s16,
              children: [
                Expanded(
                  child: AppText(
                    fund.name,
                    style: AppTypography.textBodySmall,
                  ),
                ),
                AppText(
                  '${IntFormatting.format(fund.distributionPercent)}%',
                  style: AppTypography.numberCaption,
                  color: colors.textSecondary,
                ),
              ],
            ),
            AppText(
              '${IntFormatting.format(balance)} ₽',
              style: AppTypography.numberLarge,
              color: balance < 0 ? colors.negative : colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
