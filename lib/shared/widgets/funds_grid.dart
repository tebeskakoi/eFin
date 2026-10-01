import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/data/local/database.dart';
import 'package:flutter/material.dart';

import 'fund_card.dart';

class FundsGrid extends StatelessWidget {
  final List<EnrichedFund> funds;
  final double gap;
  final void Function(EnrichedFund)? onTapCard;

  const FundsGrid({
    super.key,
    required this.funds,
    this.gap = AppSpacing.s8,
    this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    if (funds.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth = constraints.maxWidth;
        final halfWidth = (fullWidth - gap) / 2;

        // Классификация: влезает ли карточка в половину
        final classified = [
          for (final f in funds)
            (fund: f, isHalf: _neededCardWidth(context, f) <= halfWidth),
        ];

        // Жадная укладка по строкам
        final rows = <List<(EnrichedFund, bool)>>[];
        var current = <(EnrichedFund, bool)>[];
        var currentWidth = 0.0;

        for (final item in classified) {
          final w = item.isHalf ? halfWidth : fullWidth;

          if (current.isEmpty) {
            current.add((item.fund, item.isHalf));
            currentWidth = w;
          } else if (currentWidth + gap + w <= fullWidth + 0.5) {
            // 0.5 — эпсилон на случай float-погрешности
            current.add((item.fund, item.isHalf));
            currentWidth += gap + w;
          } else {
            rows.add(current);
            current = [(item.fund, item.isHalf)];
            currentWidth = w;
          }
        }
        if (current.isNotEmpty) rows.add(current);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) SizedBox(height: gap),
              _GridRow(
                children: rows[i],
                gap: gap,
                onTapCard: (fund) => onTapCard != null ? onTapCard!(fund) : null
              ),
            ],
          ],
        );
      },
    );
  }

  /// Минимальная ширина карточки, при которой текст не обрезается.
  /// Должна совпадать с реальным рендером в FundCard.
  double _neededCardWidth(BuildContext context, Fund fund) {
    final scaler = MediaQuery.textScalerOf(context);

    final namePainter = TextPainter(
      text: TextSpan(text: fund.name, style: AppTypography.textBodySmall),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();

    final percentPainter = TextPainter(
      text: TextSpan(
        text: '${fund.distributionPercent.format()} %',
        style: AppTypography.numberCaption,
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();

    // горизонтальные паддинги карточки (s4 с двух сторон) + зазор между именем и процентом
    return namePainter.width +
        percentPainter.width +
        AppSpacing.s4 * 2 +
        AppSpacing.s8;
  }
}

class _GridRow extends StatelessWidget {
  final List<(EnrichedFund, bool)> children;
  final double gap;
  final void Function(EnrichedFund)? onTapCard;

  const _GridRow({
    required this.children,
    required this.gap,
    this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    // Один элемент — растягиваем на всю ширину
    if (children.length == 1) {
      return FundCard(
        fund: children.first.$1,
        onTap: onTapCard != null ? (fund) => onTapCard!(fund) : null,
      );
    }

    // Два — каждый по половине через Expanded
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: FundCard(
            fund: children[i].$1,
            onTap: onTapCard != null ? (fund) => onTapCard!(fund) : null,
          )),
        ],
      ],
    );
  }
}