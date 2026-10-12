import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/core/theme/tokens/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/data/local/models/enriched_transaction.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow(
    this.transaction, {
    super.key,
  });

  final EnrichedTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.background),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.s32,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  transaction.counterparty ?? 'Без контрагента',
                  style: AppTypography.textBodyBold,
                ),
                AppText(
                  _buildSubtitle(),
                  style: AppTypography.textBodySmall,
                ),
              ],
            ),
          ),
          AppText(
            '${transaction.type == TransactionType.expense ? '-' : '+'}${NumberFormatting.format(transaction.amount)} ₽',
            style: AppTypography.numberMedium,
          ),
        ],
      ),
    );
  }

  String _buildSubtitle() {
    final fund = transaction.fundsName.isNotEmpty 
        ? transaction.fundsName.first 
        : 'Без фонда';
    final suffix = transaction.fundsName.length > 1 ? 'и др. ' : '';
    final category = transaction.categoryName ?? 'Без категории';
    return '$fund $suffix· $category';
  }
}
