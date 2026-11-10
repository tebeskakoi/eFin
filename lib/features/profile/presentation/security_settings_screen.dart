import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/shared/widgets/base/app_settings_switch_tile.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider).value;

    final askBeforeDelete = appState?.askBeforeDeleteTransaction ?? true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          context.l10n.securityActionsTitle,
          style: AppTypography.textH3,
        ),
        AppText(
          context.l10n.securityActionsDescription,
          style: AppTypography.textBodySmall,
          color: context.colors.textSecondary,
          overflow: TextOverflow.fade,
        ),
        const SizedBox(height: AppSpacing.s16),
        AppSettingsGroup(
          children: [
            AppSettingsSwitchTile(
              title: context.l10n.securityDeleteTransactionTitle,
              value: askBeforeDelete,
              onChanged: (newValue) async {
                await ref
                    .read(appStateDaoProvider)
                    .setAskBeforeDeleteTransaction(newValue);
              },
            ),
          ],
        ),
      ],
    );
  }
}
