import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_icon_container.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow(this.transaction, {super.key});

  final EnrichedTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isInitial = transaction.type == TransactionType.initial;

    final (icon, typeColor, amountPrefix) = switch (transaction.type) {
      TransactionType.income => (
        Icons.trending_up_rounded,
        colors.positive,
        '+',
      ),
      TransactionType.expense => (
        Icons.trending_down_rounded,
        colors.textPrimary,
        '-',
      ),
      TransactionType.initial => (Icons.flag_rounded, colors.textSecondary, ''),
    };

    final title = isInitial
        ? l10n.transactionRowInitialBalance
        : (transaction.counterparty ?? l10n.transactionRowCounterpartyDefault);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.s12,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: AppIconContainer(
              icon: icon,
              iconColor: typeColor,
              size: AppIconContainerSize.medium,
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _AccountTag(transaction.account),
                AppText(title, style: AppTypography.textBodyBold),
                AppText(
                  _buildSubtitle(l10n, isInitial),
                  style: AppTypography.textCaption,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),

          AppText(
            '$amountPrefix${NumberFormatting.format(transaction.amount)} ₽',
            style: AppTypography.numberMedium,
            color: typeColor,
          ),
        ],
      ),
    );
  }

  String _buildSubtitle(AppLocalizations l10n, bool isInitial) {
    if (isInitial) return transaction.fundsName.join(', ');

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

class _AccountTag extends StatelessWidget {
  const _AccountTag(this.account);

  final Account? account;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceDefault,
        borderRadius: AppRadii.smAll,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          Icon(
            account?.type == AccountType.debit
                ? Icons.credit_card_rounded
                : Icons.account_balance_wallet_rounded,
            size: AppSizes.xxsIconSize,
          ),
          Flexible(
            child: AppText(
              account?.name ?? context.l10n.accountDefaultName,
              style: AppTypography.textOverline,
            ),
          ),
        ],
      ),
    );
  }
}
