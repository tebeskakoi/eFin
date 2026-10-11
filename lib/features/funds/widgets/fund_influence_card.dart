import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class FundInfluenceCard extends StatelessWidget {
  const FundInfluenceCard({
    super.key,
    required this.fundName,
    required this.transactionType,
    required this.influenceAmount,
    required this.influencePercent,
  });

  final String fundName;
  final TransactionType transactionType;
  final int influenceAmount;
  final int influencePercent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s8,
        horizontal: AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceDefault,
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          Expanded(
            child: AppText(fundName, style: AppTypography.textBodyBold),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                '${transactionType.sign == -1 ? '-' : '+'}${IntFormatting.format(influenceAmount)} ₽',
                style: AppTypography.numberMedium,
              ),
              AppText(
                '${IntFormatting.format(influencePercent)}%',
                style: AppTypography.numberMicro,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
