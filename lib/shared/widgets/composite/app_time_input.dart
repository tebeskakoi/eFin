import 'package:fintuck/core/formatters/range_input_formatter.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_input.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTimeInput extends StatefulWidget {
  const AppTimeInput({
    super.key,
    required this.onTimeChanged,
    this.initialTime,
    this.hasError = false,
  });

  final ValueChanged<(String, String)> onTimeChanged;
  final DateTime? initialTime;
  final bool hasError;

  @override
  State<AppTimeInput> createState() => _AppTimeInputState();
}

class _AppTimeInputState extends State<AppTimeInput> {
  late AppFormFieldController _hourController;
  late AppFormFieldController _minuteController;

  @override
  void initState() {
    super.initState();
    _hourController = AppFormFieldController();
    _minuteController = AppFormFieldController();
    _hourController.text = widget.initialTime?.hour.toString() ?? '';
    _minuteController.text = widget.initialTime?.minute.toString() ?? '';
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _notify() =>
      widget.onTimeChanged((_hourController.text, _minuteController.text));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: AppInput(
            controller: _hourController,
            hintText: l10n.dateTimeFieldHourHint,
            centered: true,
            maxLines: 1,
            maxLength: 2,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              RangeInputFormatter(min: 0, max: 23),
            ],
            onChanged: (_) => _notify(),
          ),
        ),
        const Text(':', style: AppTypography.textBodyLargeBold),
        Expanded(
          child: AppInput(
            controller: _minuteController,
            hintText: l10n.dateTimeFieldMinuteHint,
            centered: true,
            maxLines: 1,
            maxLength: 2,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              RangeInputFormatter(min: 0, max: 59),
            ],
            onChanged: (_) => _notify(),
          ),
        ),
      ],
    );
  }
}
