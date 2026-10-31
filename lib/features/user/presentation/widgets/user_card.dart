import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  const UserCard(
    this.user, {
    super.key,
    required this.iconStatus,
    required this.status,
    this.statusColor,
    this.onTap,
  });

  final User user;
  final IconData iconStatus;
  final String status;
  final Color? statusColor;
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
            Container(
              padding: const EdgeInsets.all(AppSpacing.s8),
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_rounded,
                size: AppSizes.lIconSize,
                color: colors.textInverse,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    user.name ?? l10n.userNameDefault,
                    style: AppTypography.textBodyLargeBold,
                  ),
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      Icon(
                        iconStatus,
                        size: AppSizes.xsIconSize,
                        color: statusColor ?? colors.textSecondary,
                      ),
                      Expanded(
                        child: AppText(
                          status,
                          style: AppTypography.textCaption,
                          color: statusColor ?? colors.textSecondary,
                        ),
                      ),
                    ],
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
