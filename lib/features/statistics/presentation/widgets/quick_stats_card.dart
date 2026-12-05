import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/statistics/data/statistics_providers.dart';
import 'package:fintuck/features/statistics/domain/period_stats.dart';
import 'package:fintuck/shared/widgets/base/app_card.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuickStatsCard extends ConsumerWidget {
  const QuickStatsCard({super.key, required this.title, required this.month});

  final String title;
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(monthStatsProvider(month));

    return AppCard(
      child: statsAsync.when(
        loading: () => const CircularProgressIndicator(),
        error: (_, _) => const SizedBox.shrink(),
        data: (result) {
          if (result.isFailure) return const SizedBox.shrink();
          final stats = result.valueOrNull!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppText(title, style: AppTypography.textH4),
              const SizedBox(height: AppSpacing.s4),
              AppText(
                '+${NumberFormatting.format(stats.income)} ₽',
                style: AppTypography.numberCaption,
                color: context.colors.positive,
              ),
              AppText(
                '-${NumberFormatting.format(stats.expense)} ₽',
                style: AppTypography.numberCaption,
                color: context.colors.negative,
              ),
              const SizedBox(height: AppSpacing.s16),
              _StatsProgressBar(stats: stats),
            ],
          );
        },
      ),
    );
  }
}

class _StatsProgressBar extends StatelessWidget {
  const _StatsProgressBar({required this.stats});

  final PeriodStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final income = stats.income;
    final expense = stats.expense;

    if (income == 0 && expense == 0) {
      return _Track(color: colors.textSecondary.withValues(alpha: 0.5));
    }

    if (income == expense) return _Track(color: colors.positive);

    if (income > expense) {
      return _Track(
        color: colors.positive,
        overlayColor: colors.negative,
        overlayFactor: expense / income,
      );
    }

    return _Track(
      color: colors.negative,
      overlayColor: colors.positive,
      overlayFactor: income / expense,
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({required this.color, this.overlayColor, this.overlayFactor});

  final Color color;
  final Color? overlayColor;
  final double? overlayFactor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.quickStatsTrackHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadii.fullAll,
            ),
          ),
          if (overlayColor != null && overlayFactor != null)
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: overlayFactor,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: overlayColor!,
                  borderRadius: AppRadii.fullAll,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
