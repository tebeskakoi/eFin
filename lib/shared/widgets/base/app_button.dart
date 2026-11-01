import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

enum AppButtonStyle {
  standart,
  destructive;

  const AppButtonStyle();

  ({Color background, Color foreground}) colors(
    AppCustomColors c,
  ) {
    return switch (this) {
      AppButtonStyle.standart => (
        background: c.primary,
        foreground: c.textPrimary,
      ),
      AppButtonStyle.destructive => (
        background: c.negative,
        foreground: c.textInverse,
      ),
    };
  }
}

class AppButton extends StatelessWidget {
  const AppButton(
    this.label,
    this.onPressed, {
    super.key,
    this.style = AppButtonStyle.standart,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style; 

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: style.colors(context.colors).background,
      ),
      child: AppText(
        label,
        style: AppTypography.button,
        color: style.colors(context.colors).foreground,
      ),
    );
  }
}
