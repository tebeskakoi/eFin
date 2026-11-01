import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow(this.transaction, {super.key});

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
                  transaction.counterparty ??
                      context.l10n.transactionRowCounterpartyDefault,
                  style: AppTypography.textBodyBold,
                ),
                AppText(
                  _buildSubtitle(context.l10n),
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
    final suffix = transaction.fundsName.length > 1
        ? '${l10n.transactionRowManyFundsSuffix} '
        : '';
    final category =
        transaction.categoryName ?? l10n.transactionRowCategoryDefault;
    return '$fund $suffix· $category';
  }
}
