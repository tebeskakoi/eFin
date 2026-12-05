import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet.dart';
import 'package:fintuck/features/user/presentation/widgets/user_card.dart';
import 'package:fintuck/features/user/presentation/widgets/user_data_builder.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/base/app_settings_tile.dart';
import 'package:fintuck/shared/widgets/layout/app_settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s128,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UserDataBuilder(
            builder: (_, user, pendingCount) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s8,
                children: [
                  UserCard(
                    user,
                    pendingCount: pendingCount,
                    onTap: () => context.push(AppRoute.userProfile.path),
                  ),
                  if (user.firebaseUid == null)
                    AppButton(
                      l10n.profileAuthButton,
                      () => context.showAppBottomSheet((_) => const AuthSheet()),
                    ),
                  const SizedBox(height: AppSpacing.s8),
                  AppSettingsGroup(
                    children: [
                      AppSettingsTile(
                        icon: Icons.contrast_rounded,
                        title: l10n.appearanceHeader,
                        onTap: () => context.push(AppRoute.appearance.path),
                      ),
                      AppSettingsTile(
                        icon: Icons.fingerprint_rounded,
                        title: l10n.profileProtectionTitle,
                        onTap: () => context.push(AppRoute.security.path),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  AppSettingsGroup(
                    children: [
                      AppSettingsTile(
                        icon: Icons.help_outline_rounded,
                        title: l10n.profileHelpFundsTitle,
                        subtitle: l10n.profileHelpFundsSubtitle,
                        iconStyle: AppTileIconStyle.yellow,
                        onTap: () => context.push(
                          AppRoute.onboardingFunds.path,
                          extra: 'help',
                        ),
                      ),
                      AppSettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: l10n.profileAboutAppTitle,
                        subtitle: l10n.profileAboutAppSubtitle,
                        onTap: () => context.push(AppRoute.aboutApp.path),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
