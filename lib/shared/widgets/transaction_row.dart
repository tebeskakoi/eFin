import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/data/enricheds/enriched_transaction.dart';
import 'package:flutter/material.dart';

class TransactionRow extends StatelessWidget {
  final EnrichedTransaction enrichedTransaction;

  const TransactionRow({
    super.key,
    required this.enrichedTransaction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    enrichedTransaction.counterparty ?? "Не известно",
                    style: AppTypography.textBodyBold,
                  ),
                Text(
                  '${enrichedTransaction.fundsName.first} ${enrichedTransaction.fundsName.length > 1 ? 'и др.' : ''} · ${enrichedTransaction.categoryName}',
                  style: AppTypography.textBodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${(enrichedTransaction.type.sign * enrichedTransaction.amount).format()} ₽',
            style: AppTypography.numberMedium,
          )
        ],
      )
    );
  }
}
