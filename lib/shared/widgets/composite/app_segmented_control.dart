import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppSegmentedControl<T> extends StatelessWidget {
  AppSegmentedControl({
    super.key,
    required this.segments,
    required this.activeSegment,
    required this.onSelectionChanged,
  }) : assert(
         segments.containsKey(activeSegment),
         'activeSegment must be a key in segments',
       );

  final Map<T, String> segments;
  final T activeSegment;
  final ValueChanged<T> onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final keys = segments.keys.toList();
    final activeIndex = keys.indexOf(activeSegment);
    final count = keys.length;

    return Material(
      color: colors.surfaceDefault,
      borderRadius: AppRadii.fullAll,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final segmentWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: (activeIndex != -1 ? activeIndex : 0) * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceAction,
                    borderRadius: AppRadii.fullAll,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final entry in segments.entries)
                    Expanded(
                      child: _Segment<T>(
                        value: entry.key,
                        label: entry.value,
                        isSelected: activeSegment == entry.key,
                        onTap: onSelectionChanged,
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.value,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final T value;
  final String label;
  final bool isSelected;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => onTap(value),
        splashColor: Colors.transparent,
        borderRadius: AppRadii.fullAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.s12,
            horizontal: AppSpacing.s16,
          ),
          child: AppText(
            label,
            textAlign: TextAlign.center,
            style: isSelected
                ? AppTypography.textBodyBold
                : AppTypography.textBody,
          ),
        ),
      ),
    );
  }
}
