import 'package:fintuck/core/extensions/context_extensions.dart';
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
    return ChoiceChip(
      label: AppText(
        label,
        style: selected
            ? AppTypography.textCaptionBold
            : AppTypography.textCaption,
        color:
            labelColor ??
            (selected ? context.colors.onPrimary : context.colors.textPrimary),
      ),
      onSelected: onSelected,
      selected: selected,
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return context.colors.primary;
        }
        return customColor ?? context.colors.surfaceAction;
      }),
    );
  }
}
