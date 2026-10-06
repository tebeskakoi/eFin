import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/controls/app_chip_wrap.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:efin/shared/widgets/controls/app_error_text.dart';
import 'package:efin/shared/widgets/controls/app_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppFormField extends StatelessWidget {
  const AppFormField({
    super.key,
    required this.controller,
    this.label,
    this.description,
    this.hintText,
    this.suffixText,
    this.errorText,
    this.fastInputChips = const [],
    this.centered = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.focusNode,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? label;
  final String? description;
  final String? hintText;
  final String? suffixText;
  final String? errorText;
  final List<String> fastInputChips;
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) AppText(label!, style: AppTypography.textBodyLargeBold),
        if (description != null)
          AppText(
            description!,
            style: AppTypography.textBodySmall,
            color: colors.textSecondary,
          ),
        if (label != null || description != null) const SizedBox(height: AppSpacing.s12),

        AppInput(
          controller: controller,
          hintText: hintText,
          suffixText: suffixText,
          hasError: errorText != null,
          centered: centered,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          focusNode: focusNode,
          onChanged: onChanged,
        ),

        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.s4),
          AppErrorText(text: errorText),
        ],

        if (fastInputChips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          AppChipWrap(
            chipNames: fastInputChips,
            onSelected: (name) {
              final value = name ?? '';
              controller.text = value;
              onChanged?.call(value);
            },
            selectedName: controller.text,
          ),
        ],
      ],
    );
  }
}
