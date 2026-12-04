import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.total,
    required this.filled,
    this.isError = false,
  });

  final int total;
  final int filled;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fillColor = isError ? colors.negative : colors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isFilled = index < filled;
        final borderColor = isError
            ? colors.negative
            : isFilled
            ? colors.primary
            : colors.textSecondary.withValues(alpha: 0.3);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: isFilled
                ? AppSizes.pinDotSizeFilled
                : AppSizes.pinDotSizeEmpty,
            height: isFilled
                ? AppSizes.pinDotSizeFilled
                : AppSizes.pinDotSizeEmpty,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFilled ? fillColor : Colors.transparent,
              border: Border.all(
                color: borderColor,
                width: AppSizes.pinDotBorderWidth,
              ),
              boxShadow: isFilled && !isError
                  ? [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.4),
                        blurRadius: AppSizes.pinDotShadowBlur,
                        spreadRadius: AppSizes.pinDotShadowSpread,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}
