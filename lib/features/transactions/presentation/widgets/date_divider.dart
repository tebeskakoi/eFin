import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/core/theme/tokens/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/base/app_divider.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class DateDivider extends StatelessWidget {
  static const _months = [
    'января', 'февраля', 'марта', 'апреля',
    'мая', 'июня', 'июля', 'августа',
    'сентября', 'октября', 'ноября', 'декабря',
  ];

  const DateDivider({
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
