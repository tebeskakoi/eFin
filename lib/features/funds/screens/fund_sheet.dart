import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/format_utils.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:flutter/material.dart';

class FundSheet extends StatelessWidget {
  final Fund fund;

  const FundSheet({
    super.key,
    required this.fund,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s4,
        children: [
          Container(
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.all(Radius.circular(AppRadii.lg)),
            ),
            padding: EdgeInsets.all(AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: AppSpacing.s2),
                Container(
                  width: 160,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.textPrimary,
                    borderRadius: AppRadii.fullAll,
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Row(
                  spacing: AppSpacing.s2,
                  children: [
                    Text(
                      fund.name,
                      style: AppTypography.textBodyLarge,
                    ),
                    Text(
                      '${ScaledDecimal.format(fund.distributionPercent)} %',
                      style: AppTypography.numberSmall.copyWith(color: colors.bgEffect),
                    )
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${FormatUtils.formatAmount(fund.balance ?? 0)} ₽',
                    style: AppTypography.numberHero,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.s4,
              right: AppSpacing.s4,
              bottom: AppSpacing.s8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton(
                  onPressed: () {},
                  child: Column(
                    children: [
                      Icon(Icons.create_rounded),
                      Text("Редактировать")
                    ],
                  )
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
