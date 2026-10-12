import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppErrorText extends StatelessWidget {
  const AppErrorText({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();

    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        Icon(
          Icons.error_outline,
          size: AppSizes.errorIconSize,
          color: colors.negative,
        ),
        Expanded(
          child: AppText(
            text!,
            style: AppTypography.textBodySmall,
            color: colors.negative,
            overflow: TextOverflow.clip,
          ),
        ),
      ],
    );
  }
}
