import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.firstButton,
    required this.secondButton,
  });

  final String title;
  final String content;
  final Widget firstButton;
  final Widget secondButton;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    required Widget firstButton,
    required Widget secondButton,
  }) {
    return showDialog(
      context: context,
      builder: (context) {
        return AppAlertDialog(
          title: title,
          content: content,
          firstButton: firstButton,
          secondButton: secondButton,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText(
              title,
              style: AppTypography.textH4,
              overflow: TextOverflow.fade,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppText(
              content,
              style: AppTypography.textBodySmall,
              overflow: TextOverflow.fade,
            ),
            const SizedBox(height: AppSpacing.s16),
            Row(
              spacing: AppSpacing.s8,
              children: [firstButton, secondButton],
            ),
          ],
        ),
      ),
    );
  }
}
