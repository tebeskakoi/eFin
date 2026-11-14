import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_divider.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateDivider extends StatelessWidget {
  const DateDivider({super.key, required this.dateTime});

  final DateTime dateTime;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String prefix = '';
    if (targetDate == today) {
      prefix = '${context.l10n.dateDividerToday}, ';
    } else if (targetDate == yesterday) {
      prefix = '${context.l10n.dateDividerYesterday}, ';
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          AppText(
            '$prefix${DateFormat('d MMMM y', 'ru').format(dateTime)}',
            style: AppTypography.textCaption,
            color: context.colors.textSecondary,
          ),
          const Expanded(child: AppDivider()),
        ],
      ),
    );
  }
}
