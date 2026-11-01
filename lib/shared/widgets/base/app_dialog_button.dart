import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

enum AppDialogButtonType { destructive, cancel }

class AppDialogButton extends StatelessWidget {
  const AppDialogButton(
    this.label, {
    super.key,
    required this.type,
    this.action,
  });

  final String label;
  final AppDialogButtonType type;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    final isDestructive = type == AppDialogButtonType.destructive;

    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pop(false);
          if (action != null) action!();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isDestructive
              ? context.colors.negative
              : context.colors.surfaceAction,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
        ),
        child: AppText(
          label,
          style: AppTypography.buttonSmall,
          color: isDestructive
              ? context.colors.textInverse
              : context.colors.textPrimary,
        ),
      ),
    );
  }
}
