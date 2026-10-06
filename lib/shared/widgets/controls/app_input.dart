import 'package:efin/core/theme/app_sizes.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatelessWidget {
  const AppInput({
    super.key,
    required this.controller,
    this.hintText,
    this.suffixText,
    this.hasError = false,
    this.centered = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.focusNode,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final String? suffixText;
  final bool hasError;
  final bool centered;
  final int maxLines;
  final int? maxLength;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    final errorBorder = hasError
        ? OutlineInputBorder(
            borderSide: BorderSide(
              color: colors.negative,
              width: AppSizes.outlinedBorderWidth,
            ),
          )
        : null;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      maxLines: maxLines,
      maxLength: maxLength,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      cursorColor: colors.primary,
      decoration: InputDecoration(
        hintText: hintText,
        counterText: '',
        border: errorBorder,
        enabledBorder: errorBorder,
        focusedBorder: errorBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffixText != null
            ? Padding(
                padding: const EdgeInsets.only(right: AppSpacing.s16),
                child: AppText(
                  suffixText!,
                  style: AppTypography.textBodyBold,
                ),
              )
            : null,
      ),
    );
  }
}
