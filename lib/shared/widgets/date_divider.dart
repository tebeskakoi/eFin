import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class DateDivider extends StatelessWidget {
  final DateTime dateTime;

  const DateDivider({
    super.key,
    required this.dateTime,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.s8,
        children: [
          Text(
            '${dateTime.day} ${[
              'января',
              'февраля',
              'марта',
              'апреля',
              'мая',
              'июня',
              'июля',
              'августа',
              'сентября',
              'октября',
              'ноября',
              'декабря',
            ][dateTime.month - 1]} ${dateTime.year}',
            style: AppTypography.textCaption.copyWith(color: colors.textSecondary),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                color: colors.textSecondary
              ),
            ),
          ),
        ],
      ),
    );
  }
}
