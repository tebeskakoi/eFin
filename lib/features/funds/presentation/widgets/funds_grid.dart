import 'dart:math';

import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:flutter/material.dart';

import 'fund_card.dart';

class FundsGrid extends StatelessWidget {
  const FundsGrid(
    this.funds, {
    super.key,
    required this.onTapCard,
  });

  final List<EnrichedFund> funds;
  final void Function(EnrichedFund) onTapCard;

  @override
  Widget build(BuildContext context) {
    if (funds.isEmpty) return const SizedBox.shrink();

    const gap = AppSpacing.s8;

    return LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = (constraints.maxWidth - gap) / 2;
        final scaler = MediaQuery.textScalerOf(context);

        final rows = <List<Expanded>>[];
        var current = <Expanded>[];

        for (final fund in funds) {
          final card = Expanded(child: FundCard(fund, onTap: onTapCard));

          if (_neededCardWidth(fund, scaler) > halfWidth) {
            rows.add([card]);
          } else {
            current.add(card);
            if (current.length == 2) {
              rows.add(current);
              current = [];
            }
          }
        }
        if (current.isNotEmpty) rows.add(current);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            for (final row in rows)
              Row(spacing: AppSpacing.s8, children: row),
          ],
        );
      },
    );
  }

  double _neededCardWidth(EnrichedFund fund, TextScaler scaler) {
    final nameW = _textWidth(fund.name, AppTypography.textBodySmall, scaler);
    final percentW = _textWidth(
      '${NumberFormatting.format(fund.distributionPercent)}%',
      AppTypography.numberCaption,
      scaler
    );
    final balanceW = _textWidth(
      '${NumberFormatting.format(fund.balance ?? 0)} ₽',
      AppTypography.numberLarge,
      scaler
    );

    return AppSpacing.s16 * 2 + max(nameW + percentW + AppSpacing.s16, balanceW);
  }

  double _textWidth(String text, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();
    return painter.width;
  }
}
