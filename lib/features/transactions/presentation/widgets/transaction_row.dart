import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/core/theme/tokens/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/data/local/models/enriched_transaction.dart';
import 'package:efin/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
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
                  transaction.counterparty ?? l10n.transactionRowCounterpartyDefault,
                  style: AppTypography.textBodyBold,
                ),
                AppText(
                  _buildSubtitle(l10n),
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

  String _buildSubtitle(AppLocalizations l10n) {
    final fund = transaction.fundsName.isNotEmpty 
        ? transaction.fundsName.first 
        : l10n.transactionRowFundDefault;
    final suffix = transaction.fundsName.length > 1 ? '${l10n.transactionRowManyFundsSuffix} ' : '';
    final category = transaction.categoryName ?? l10n.transactionRowCategoryDefault;
    return '$fund $suffix· $category';
  }
}
