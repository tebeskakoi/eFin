import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/shared/widgets/base/app_card.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AccountOverviewCard extends StatelessWidget {
  const AccountOverviewCard(this.account, {super.key, required this.onEdit});

  final EnrichedAccount account;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final isDebit = account.type == AccountType.debit;

    final name = account.name ?? l10n.accountDefaultName;
    final balance = account.balance ?? 0;
    final bankName =
        account.bankName ??
        (isDebit ? l10n.accountTypeDebit : l10n.accountTypeCash);

    return AppCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  spacing: AppSpacing.s12,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: isDebit
                            ? colors.backgroundInverse
                            : colors.primary,
                        borderRadius: AppRadii.smdAll,
                      ),
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      child: Icon(
                        isDebit
                            ? Icons.credit_card_rounded
                            : Icons.account_balance_wallet_rounded,
                        color: isDebit
                            ? colors.textInverse
                            : colors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: AppText(
                        bankName,
                        style: AppTypography.textBodySmallBold,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(onTap: onEdit, icon: Icons.edit_rounded),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(name, style: AppTypography.textH3),
              AppText(
                '${NumberFormatting.format(balance)} ₽',
                style: AppTypography.numberHero,
                color: balance < 0 ? colors.negative : colors.textPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
