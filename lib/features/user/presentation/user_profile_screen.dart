import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet.dart';
import 'package:fintuck/features/user/presentation/widgets/user_avatar.dart';
import 'package:fintuck/features/user/presentation/widgets/user_data_builder.dart';
import 'package:fintuck/features/user/presentation/widgets/user_sync_status.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/base/app_dialog_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_alert_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return UserDataBuilder(
      builder: (_, user, pendingCount) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceDefault,
                borderRadius: AppRadii.mdAll,
              ),
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                spacing: AppSpacing.s8,
                children: [
                  const UserAvatar(size: AppSizes.lUserAvatarSize),
                  AppText(
                    user.name ?? context.l10n.userNameDefault,
                    style: AppTypography.textBodyLargeBold,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceDefault,
                borderRadius: AppRadii.mdAll,
              ),
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppText(
                    context.l10n.userProfileSyncCardHeader,
                    style: AppTypography.textBodyLargeBold,
                  ),
                  UserSyncStatus(user: user, pendingCount: pendingCount),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            if (user.firebaseUid == null)
              AppButton(
                context.l10n.profileAuthButton,
                () => _showSheet(context, (_) => const AuthSheet()),
              )
            else
              AppButton(
                context.l10n.userProfileSignOutButton,
                style: AppButtonStyle.destructive,
                () => AppAlertDialog.show(
                  context,
                  title: context.l10n.userProfileSignOutAlertDialogTitle,
                  content: context.l10n.userProfileSignOutAlertDialogContent,
                  firstButton: AppDialogButton(
                    context.l10n.userProfileSignOutAlertDialogConfirm,
                    type: AppDialogButtonType.destructive,
                    action: () => ref.read(authRepositoryProvider).signOut(),
                  ),
                  secondButton: AppDialogButton(
                    context.l10n.userProfileSignOutAlertDialogCancel,
                    type: AppDialogButtonType.cancel,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showSheet(BuildContext context, WidgetBuilder builder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: builder,
    );
  }
}
