import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:flutter/material.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actions = const [],
  });

  final String title;
  final List<AppIconButton> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: AppSpacing.s32,
      children: [
        Expanded(child: AppText(title, style: AppTypography.textH2)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: actions,
        ),
      ],
    );
  }
}
