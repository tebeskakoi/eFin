import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/features/user/presentation/widgets/user_avatar.dart';
import 'package:fintuck/features/user/presentation/widgets/user_sync_status.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  const UserCard(
    this.user, {
    super.key,
    required this.pendingCount,
    this.onTap,
  });

  final User user;
  final int pendingCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return InkWell(
      onTap: onTap,
      customBorder: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surfaceDefault,
          borderRadius: AppRadii.mdAll,
        ),
        child: Row(
          spacing: AppSpacing.s16,
          children: [
            const UserAvatar(size: AppSizes.mUserAvatarSize),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    user.name ?? l10n.userNameDefault,
                    style: AppTypography.textBodyLargeBold,
                  ),
                  UserSyncStatus(
                    user: user,
                    pendingCount: pendingCount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
