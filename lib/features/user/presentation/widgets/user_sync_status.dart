import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class UserSyncStatus extends StatelessWidget {
  const UserSyncStatus({
    super.key,
    required this.user,
    required this.pendingCount,
  });

  final User user;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    final IconData icon;
    final String text;
    Color color = colors.textSecondary;

    if (user.firebaseUid == null) {
      icon = Icons.cloud_off_rounded;
      text = l10n.userStatusOffline;
    } else if (pendingCount == 0) {
      icon = Icons.cloud_queue_rounded;
      text = l10n.userStatusSynced;
    } else {
      icon = Icons.error_outline_rounded;
      text = l10n.userStatusNotSynced(pendingCount);
      color = colors.negative;
    }

    return Row(
      spacing: AppSpacing.s8,
      children: [
        Icon(icon, size: AppSizes.xsIconSize, color: color),
        Expanded(
          child: AppText(
            text,
            style: AppTypography.textCaption,
            color: color,
          ),
        ),
      ],
    );
  }
}
