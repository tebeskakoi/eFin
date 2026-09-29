import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class AppSegmentedControl<T> extends StatelessWidget {
  final Map<T, String> segments;
  final T activeSegment;
  final ValueChanged<T> onSelectionChanged;

  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.activeSegment,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final keys = segments.keys.toList();
    final activeIndex = keys.indexOf(activeSegment);
    final count = keys.length;

    return Material(
      color: colors.surfaceDefault,
      borderRadius: AppRadii.fullAll,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              // Индикатор — ползёт к активному сегменту
              AnimatedPositioned(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                left: activeIndex * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceAction,
                    borderRadius: AppRadii.fullAll,
                  ),
                ),
              ),

              // Сами сегменты поверх индикатора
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
  final T value;
  final String label;
  final bool isSelected;
  final ValueChanged<T> onTap;

  const _Segment({
    required this.value,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(value),
      splashColor: Colors.transparent,
      borderRadius: AppRadii.fullAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s4,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: isSelected
              ? AppTypography.textBodyBold
              : AppTypography.textBody,
        ),
      ),
    );
  }
}
