import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/shared/widgets/base/app_divider.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateDivider extends StatelessWidget {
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
            DateFormat('d MMMM y', 'ru').format(dateTime),
            style: AppTypography.textCaption,
            color: colors.textSecondary,
          ),
          const AppDivider(),
        ],
      ),
    );
  }
}
