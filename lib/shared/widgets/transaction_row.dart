import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/format_utils.dart';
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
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
            '${FormatUtils.formatAmount((transaction.type == TransactionType.expense ? -1 : 1) * transaction.amount)} ₽',
            style: AppTypography.numberMedium,
          )
        ],
      )
    );
  }
}
