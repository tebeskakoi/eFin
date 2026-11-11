import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/features/accounts/presentation/widgets/account_selection_card.dart';
import 'package:flutter/material.dart';

class AccountSelector extends StatelessWidget {
  const AccountSelector({
    super.key,
    required this.accounts,
    required this.selectedUuid,
    required this.onAccountSelected,
  });

  final List<EnrichedAccount> accounts;
  final String? selectedUuid;
  final ValueChanged<EnrichedAccount> onAccountSelected;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) return const SizedBox.shrink();

    if (accounts.length == 1) {
      final acc = accounts[0];
      return AccountSelectionCard(
        acc,
        isSelected: acc.uuid == selectedUuid,
      );
    }

    final cardWidth = MediaQuery.sizeOf(context).width * AppSizes.accountSelectionWidthFactor;

    return SizedBox(
      height: AppSizes.accountSelectionCardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: accounts.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s8),
        itemBuilder: (_, index) {
          final account = accounts[index];

          return SizedBox(
            width: cardWidth,
            child: AccountSelectionCard(
              account,
              isSelected: account.uuid == selectedUuid,
              onTap: onAccountSelected,
            ),
          );
        },
      ),
    );
  }
}
