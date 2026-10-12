import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class SheetLayout extends StatelessWidget {
  const SheetLayout({
    super.key,
    required this.title,
    required this.children,
    required this.action,
    this.description,
  });

  final String title;
  final List<Widget> children;
  final Widget action;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          title,
          style: AppTypography.textH1,
          overflow: TextOverflow.fade,
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.s4),
          AppText(
            description!,
            overflow: TextOverflow.clip,
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.s16,
              children: children,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        action,
      ],
    );
  }
}
