import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/funds/presentation/sheets/create_fund_sheet.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/base/app_action_button.dart';
import 'package:fintuck/shared/widgets/layout/app_drag_handle.dart';
import 'package:flutter/material.dart';

class FundSheet extends StatelessWidget {
  const FundSheet({
    super.key,
    required this.fund,
  });

  final EnrichedFund fund;

  void _showEditFundSheet(BuildContext context) {
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    Navigator.of(context).pop();
    showModalBottomSheet(
      context: rootContext,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => CreateFundSheet(editingFund: fund),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return ModalFormSheet(
      padding: null,
      showDragHandle: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Container(
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: AppRadii.lgAll,
            ),
            padding: const EdgeInsets.only(
              right: AppSpacing.s16,
              left: AppSpacing.s16,
              bottom: AppSpacing.s16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppDragHandle(),
                const SizedBox(height: AppSpacing.s32),
                Row(
                  spacing: AppSpacing.s8,
                  children: [
                    AppText(
                      fund.name,
                      style: AppTypography.textBodyLarge,
                    ),
                    AppText(
                      '${NumberFormatting.format(fund.distributionPercent)}%',
                      style: AppTypography.numberSmall,
                      color: colors.overlayBlack50,
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    '${NumberFormatting.format(fund.balance ?? 0)} ₽',
                    style: AppTypography.numberHero,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.s16,
              right: AppSpacing.s16,
              bottom: AppSpacing.s32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppActionButton(
                  icon: Icons.create_rounded,
                  label: l10n.fundSheetEditButton,
                  onPressed: () => _showEditFundSheet(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
