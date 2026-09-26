import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatelessWidget {
  final String? label;
  final String? description;
  final String? hintText;
  final String? suffixText;
  final String? errorText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  const AppInput({
    super.key,
    this.label,
    this.description,
    this.hintText,
    this.suffixText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.inputFormatters,
  });

  OutlineInputBorder _errorBorder(AppCustomColors colors) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: colors.negative, width: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.textBodyLargeBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],

        if (description != null) ...[
          Text(
            description!,
            style: AppTypography.textBodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],

        if (label != null) ...[const SizedBox(height: AppSpacing.s3)],

        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: enabled,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          style: AppTypography.textBody.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            suffixIcon: suffixText != null
                ? Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.s4),
                    child: Text(
                      suffixText!,
                      style: AppTypography.textBodyBold.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            hintText: hintText,
            errorText: null,
            enabledBorder: hasError ? _errorBorder(colors) : null,
            focusedBorder: hasError ? _errorBorder(colors) : null,
            errorBorder: hasError ? _errorBorder(colors) : null,
            focusedErrorBorder: hasError ? _errorBorder(colors) : null,
            enabled: enabled,
          ),
        ),

        if (hasError) ...[
          const SizedBox(height: AppSpacing.s1),
          Row(
            children: [
              Icon(Icons.error_outline, size: 20, color: colors.negative),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  errorText!,
                  style: AppTypography.textBodySmall.copyWith(
                    color: colors.negative,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
