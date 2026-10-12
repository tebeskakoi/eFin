import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatefulWidget {
  const AppInput({
    super.key,
    required this.controller,
    this.hintText,
    this.suffixText,
    this.centered = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.lostFocusFormatter,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final AppFormFieldController controller;
  final String? hintText;
  final String? suffixText;
  final bool centered;
  final int maxLines;
  final int? maxLength;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String Function(String)? lostFocusFormatter;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) return;

    final currentText = widget.controller.text;
    final formatter = widget.lostFocusFormatter;
    if (formatter == null) return;

    final formattedValue = formatter(currentText);
    if (formattedValue == currentText) return;

    widget.controller.text = formattedValue;
    widget.onChanged?.call(formattedValue);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    final errorBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: colors.negative,
        width: AppSizes.outlinedBorderWidth,
      ),
    );

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final hasError = widget.controller.errorText != null;
        final border = hasError ? errorBorder : null;

        return TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textAlign: widget.centered ? TextAlign.center : TextAlign.start,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          cursorColor: colors.primary,
          textInputAction: widget.textInputAction,
          onChanged: (s) {
            widget.controller.clearError();
            widget.onChanged?.call(s);
          },
          decoration: InputDecoration(
            hintText: widget.hintText,
            counterText: '',
            border: border,
            enabledBorder: border,
            focusedBorder: border,
            errorBorder: border,
            focusedErrorBorder: border,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            suffixIcon: widget.suffixText != null
                ? Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.s16),
                    child: AppText(
                      widget.suffixText!,
                      style: AppTypography.textBodyBold,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
