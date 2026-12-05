import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/security/data/app_lock_notifier.dart';
import 'package:fintuck/features/security/data/security_providers.dart';
import 'package:fintuck/shared/widgets/base/app_dialog_button.dart';
import 'package:fintuck/shared/widgets/base/app_settings_switch_tile.dart';
import 'package:fintuck/shared/widgets/base/app_settings_tile.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_alert_dialog.dart';
import 'package:fintuck/shared/widgets/layout/app_settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final appState = ref.watch(appStateProvider).value;
    final lockState = ref.watch(appLockProvider).value;
    final biometricAvailability = ref
        .watch(biometricAvailabilityProvider)
        .value;

    final hasPin = lockState?.hasPin ?? false;
    final biometricAvailable = biometricAvailability ?? false;
    final isBiometricEnabled = lockState?.isBiometricEnabled ?? false;
    final askBeforeDelete = appState?.askBeforeDeleteTransaction ?? true;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s128,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            l10n.securityAppAccessSectionTitle,
            style: AppTypography.textH3,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppSettingsGroup(
            children: [
              AppSettingsSwitchTile(
                title: l10n.securityPinToggleTitle,
                value: hasPin,
                onChanged: (enabled) async {
                  if (enabled) {
                    await context.push(AppRoute.pinSetup.path);
                    return;
                  }

                  await AppAlertDialog.show(
                    context,
                    title: l10n.securityDisablePinDialogTitle,
                    content: l10n.securityDisablePinDialogContent,
                    firstButtonBuilder: (_) => AppDialogButton(
                      l10n.securityDisablePinCancel,
                      type: AppDialogButtonType.cancel,
                    ),
                    secondButtonBuilder: (_) => AppDialogButton(
                      l10n.securityDisablePinConfirm,
                      type: AppDialogButtonType.destructive,
                      action: () =>
                          ref.read(appLockProvider.notifier).removePin(),
                    ),
                  );
                },
              ),
              if (hasPin)
                AppSettingsTile(
                  icon: Icons.password,
                  title: l10n.securityChangePinTitle,
                  iconStyle: AppTileIconStyle.yellow,
                  onTap: () => context.push(AppRoute.pinSetup.path),
                ),
            ],
          ),
          if (hasPin && biometricAvailable) ...[
            const SizedBox(height: AppSpacing.s16),
            AppSettingsGroup(
              children: [
                AppSettingsSwitchTile(
                  title: l10n.securityBiometricToggleTitle,
                  value: isBiometricEnabled,
                  onChanged: (enabled) async {
                    if (enabled) {
                      await ref
                          .read(appLockProvider.notifier)
                          .enableBiometrics(reason: l10n.biometricReason);
                    } else {
                      await ref
                          .read(appLockProvider.notifier)
                          .disableBiometrics();
                    }
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s32),
          AppText(l10n.securityActionsTitle, style: AppTypography.textH3),
          AppText(
            l10n.securityActionsDescription,
            style: AppTypography.textBodySmall,
            color: context.colors.textSecondary,
            overflow: TextOverflow.fade,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppSettingsGroup(
            children: [
              AppSettingsSwitchTile(
                title: l10n.securityDeleteTransactionTitle,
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
      ),
    );
  }
}
