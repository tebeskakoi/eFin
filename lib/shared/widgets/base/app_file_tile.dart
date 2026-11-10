import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppFileTile extends StatelessWidget {
  const AppFileTile({
    super.key,
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Row(
          spacing: AppSpacing.s32,
          children: [
            Expanded(
              child: AppText(
                title,
                style: AppTypography.textBodySmall,
                overflow: TextOverflow.fade,
              ),
            ),
            Icon(
              Icons.call_made_rounded,
              color: context.colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
