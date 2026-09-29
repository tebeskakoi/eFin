import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final List<Widget> actions;

  const SectionHeader({
    super.key,
    required this.label,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: AppSpacing.s8),
            child: Text(
              label,
              style: AppTypography.textH2.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        if (actions.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s8),
                actions[i],
              ],
            ],
          ),
      ],
    );
  }
}
