import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:flutter/material.dart';

class TransactionRow extends StatelessWidget {
  final Transaction transaction;

  const TransactionRow({
    super.key,
    required this.transaction,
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
                    transaction.counterparty ?? "Не известно",
                    style: AppTypography.textBodyBold,
                  ),
                Text(
                  '${transaction.fundsName!.first} ${transaction.fundsName!.length > 1 ? 'и др.' : ''} · ${transaction.categoryName}',
                  style: AppTypography.textBodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${(transaction.type.sign * transaction.amount).format()} ₽',
            style: AppTypography.numberMedium,
          )
        ],
      )
    );
  }
}
