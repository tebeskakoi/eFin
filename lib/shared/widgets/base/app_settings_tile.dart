import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

enum AppTileIconStyle {
  yellow,
  black,
  white;

  const AppTileIconStyle();

  ({Color background, Color foreground}) colors(AppCustomColors c) {
    return switch (this) {
      AppTileIconStyle.yellow => (
        background: c.primary,
        foreground: c.textPrimary,
      ),
      AppTileIconStyle.black => (
        background: c.backgroundInverse,
        foreground: c.textInverse,
      ),
      AppTileIconStyle.white => (
        background: c.background,
        foreground: c.textPrimary,
      ),
    };
  }
}

enum AppTileTrailing { navigate, externalLink }

class AppSettingsTile extends StatelessWidget {
  const AppSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.iconStyle = AppTileIconStyle.black,
    this.trailingType = AppTileTrailing.navigate,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final AppTileIconStyle iconStyle;
  final AppTileTrailing trailingType;

  @override
  Widget build(BuildContext context) {
    final iconColors = iconStyle.colors(context.colors);

    return InkWell(
      onTap: onTap,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          spacing: AppSpacing.s16,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: iconColors.background,
                borderRadius: AppRadii.smAll,
              ),
              child: Icon(
                icon,
                size: AppSizes.xsIconSize,
                color: iconColors.foreground,
              ),
            ),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(title, style: AppTypography.textBodySmallBold),
                  if (subtitle != null)
                    AppText(
                      subtitle!,
                      style: AppTypography.textCaption,
                      color: context.colors.textSecondary,
                    ),
                ],
              ),
            ),

            Icon(
              trailingType == AppTileTrailing.navigate
                  ? Icons.chevron_right_rounded
                  : Icons.call_made_rounded,
              color: context.colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
