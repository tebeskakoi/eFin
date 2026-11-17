import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class PinHeader extends StatelessWidget {
  const PinHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Container(
          width: AppSizes.pinHeaderIconContainerSize,
          height: AppSizes.pinHeaderIconContainerSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary.withValues(alpha: 0.2),
          ),
          child: Icon(
            Icons.lock_rounded,
            color: colors.primary,
            size: AppSizes.lIconSize,
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppText(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.textH2,
        ),
        AppText(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTypography.textBodySmall,
          color: colors.textSecondary,
        ),
      ],
    );
  }
}
