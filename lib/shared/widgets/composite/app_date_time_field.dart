import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/composite/app_calendar.dart';
import 'package:fintuck/shared/widgets/composite/app_error_text.dart';
import 'package:fintuck/shared/widgets/composite/app_time_input.dart';
import 'package:flutter/material.dart';

class AppDateTimeField extends StatefulWidget {
  const AppDateTimeField({
    super.key,
    required this.onDateChanged,
    this.initialDate,
    this.errorText,
  });

  final ValueChanged<DateTime> onDateChanged;
  final DateTime? initialDate;
  final String? errorText;

  @override
  State<AppDateTimeField> createState() => _AppDateTimeFieldState();
}

class _AppDateTimeFieldState extends State<AppDateTimeField> {
  late DateTime _selectedDate;
  String? _hour;
  String? _minute;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _hour = widget.initialDate?.hour.toString().padLeft(2, '0');
    _minute = widget.initialDate?.minute.toString().padLeft(2, '0');
  }

  @override
  void didUpdateWidget(covariant AppDateTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != oldWidget.initialDate) {
      _selectedDate = widget.initialDate ?? DateTime.now();
      _hour = widget.initialDate?.hour.toString().padLeft(2, '0');
      _minute = widget.initialDate?.minute.toString().padLeft(2, '0');
    }
  }

  void _notify() => widget.onDateChanged(
    DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      (int.tryParse(_hour ?? '') ?? 0).clamp(0, 23),
      (int.tryParse(_minute ?? '') ?? 0).clamp(0, 59),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(
          l10n.dateTimeFieldLabel,
          style: AppTypography.textBodyLargeBold,
        ),
        const SizedBox(height: AppSpacing.s12),
        AppCalendar(
          initialDate: widget.initialDate,
          onDateChanged: (d) {
            _selectedDate = d;
            _notify();
          },
        ),
        const SizedBox(height: AppSpacing.s12),
        AppTimeInput(
          initialTime: widget.initialDate,
          hasError: widget.errorText != null,
          onTimeChanged: (time) {
            _hour = time.$1;
            _minute = time.$2;
            _notify();
          },
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpacing.s4),
          AppErrorText(text: widget.errorText),
        ],
      ],
    );
  }
}
