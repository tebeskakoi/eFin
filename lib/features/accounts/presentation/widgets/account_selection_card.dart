import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/shared/widgets/base/app_card.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AccountSelectionCard extends StatelessWidget {
  const AccountSelectionCard(
    this.account, {
    super.key,
    this.onTap,
    this.isSelected = false,
  });

  final EnrichedAccount account;
  final Function(EnrichedAccount account)? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final isDebit = account.type == AccountType.debit;
    final balance = account.balance ?? 0;

    final name = account.name ?? l10n.accountDefaultName;
    final bankName =
        account.bankName ??
        (isDebit ? l10n.accountTypeDebit : l10n.accountTypeCash);

    final primaryColor = isSelected ? colors.textInverse : colors.textPrimary;
    final secondaryColor = isSelected
        ? colors.textInverse.withValues(alpha: 0.7)
        : colors.textSecondary;

    final iconBg = !isDebit
        ? colors.primary
        : (isSelected ? colors.background : colors.backgroundInverse);
    final iconColor = isDebit && !isSelected
        ? colors.textInverse
        : colors.textPrimary;

    return SizedBox(
      height: AppSizes.accountSelectionCardHeight,
      child: GestureDetector(
        onTap: onTap != null ? () => onTap!(account) : null,
        child: AppCard(
          color: isSelected ? colors.backgroundInverse : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: AppSpacing.s12,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: AppRadii.smdAll,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    child: Icon(
                      isDebit
                          ? Icons.credit_card_rounded
                          : Icons.account_balance_wallet_rounded,
                      color: iconColor,
                      size: AppSizes.sIconSize,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          name,
                          style: AppTypography.textBodyBold,
                          color: primaryColor,
                        ),
                        AppText(
                          bankName,
                          style: AppTypography.textCaption,
                          color: secondaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    '${NumberFormatting.format(balance)} ₽',
                    style: AppTypography.numberMedium,
                    color: balance < 0 ? colors.negative : primaryColor,
                  ),
                  if (isSelected)
                    AppText(
                      l10n.accountSelectedLabel,
                      style: AppTypography.textCaptionBold,
                      color: secondaryColor,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
