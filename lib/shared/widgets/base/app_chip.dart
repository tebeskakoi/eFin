import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    required this.onSelected,
    this.selected = false,
    this.customColor,
    this.labelColor,
  });

  final String label;
  final ValueChanged<bool> onSelected;
  final bool selected;
  final Color? customColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return ChoiceChip(
      label: AppText(
        label,
        style: selected
            ? AppTypography.textCaptionBold
            : AppTypography.textCaption,
        color: labelColor,
      ),
      onSelected: onSelected,
      selected: selected,
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.primary;
        return customColor ?? colors.surfaceAction;
      }),
    );
  }
}
