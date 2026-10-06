import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/base/app_divider.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppDateDivider extends StatelessWidget {
  static const _months = [
    'января', 'февраля', 'марта', 'апреля',
    'мая', 'июня', 'июля', 'августа',
    'сентября', 'октября', 'ноября', 'декабря',
  ];

  const AppDateDivider({
    super.key,
    required this.dateTime,
  });

  final DateTime dateTime;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          AppText(
            '${dateTime.day} ${_months[dateTime.month - 1]} ${dateTime.year}',
            style: AppTypography.textCaption,
            color: colors.textSecondary,
          ),
          const AppDivider(),
        ],
      ),
    );
  }
}
