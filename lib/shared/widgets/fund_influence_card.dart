import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:flutter/material.dart';

class FundInfluenceCard extends StatelessWidget {
  final String fundName;
  final int influenceAmount;
  final int influencePercent;
  final TransactionType transactionType;

  const FundInfluenceCard({
    super.key,
    required this.fundName,
    required this.influenceAmount,
    required this.influencePercent,
    required this.transactionType,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.s2,
        horizontal: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: colors.bgBlocks,
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          Expanded(
            child: Text(
              fundName,
              style: AppTypography.textBodyBold,
              maxLines: 1,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${transactionType == TransactionType.expense ? '-' : '+'}${FormatUtils.formatAmount(influenceAmount)} ₽',
                style: AppTypography.numberMedium,
                maxLines: 1,
              ),
              Text(
                '${ScaledDecimal.format(influencePercent)}%',
                style: AppTypography.numberMicro,
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
