import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/shared/widgets/base/app_card.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class FundCard extends StatelessWidget {
  const FundCard(this.fund, {super.key, this.onTap});

  final EnrichedFund fund;
  final void Function(EnrichedFund)? onTap;

  @override
  Widget build(BuildContext context) {
    final balance = fund.balance ?? 0;

    return InkWell(
      onTap: onTap != null ? () => onTap!(fund) : null,
      customBorder: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: AppSpacing.s16,
              children: [
                Expanded(
                  child: AppText(fund.name, style: AppTypography.textBodySmall),
                ),
                AppText(
                  '${NumberFormatting.format(fund.distributionPercent)}%',
                  style: AppTypography.numberCaption,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
            AppText(
              '${NumberFormatting.format(balance)} ₽',
              style: AppTypography.numberLarge,
              color: balance < 0
                  ? context.colors.negative
                  : context.colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
