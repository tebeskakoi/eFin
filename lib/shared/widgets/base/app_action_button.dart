import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

enum AppActionButtonStyle {
  filled,
  outlined,
  negative,
  positive;

  const AppActionButtonStyle();

  ({Color background, Color border, Color foreground}) colors(
    AppCustomColors c,
  ) {
    return switch (this) {
      AppActionButtonStyle.filled => (
        background: c.primary,
        border: Colors.transparent,
        foreground: c.textPrimary,
      ),
      AppActionButtonStyle.outlined => (
        background: Colors.transparent,
        border: c.primary,
        foreground: c.textPrimary,
      ),
      AppActionButtonStyle.negative => (
        background: c.negative,
        border: Colors.transparent,
        foreground: c.textInverse,
      ),
      AppActionButtonStyle.positive => (
        background: c.positive,
        border: Colors.transparent,
        foreground: c.textInverse,
      ),
    };
  }
}

class AppActionButton extends StatelessWidget {
  const AppActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.style = AppActionButtonStyle.outlined,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final AppActionButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final s = style.colors(context.colors);

    return InkWell(
      onTap: onPressed,
      borderRadius: AppRadii.smAll,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: s.background,
          border: Border.all(color: s.border),
          borderRadius: AppRadii.smAll,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: AppSizes.lIconSize, color: s.foreground),
            AppText(
              label,
              style: AppTypography.buttonSmall,
              color: s.foreground,
            ),
          ],
        ),
      ),
    );
  }
}
