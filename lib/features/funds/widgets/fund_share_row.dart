import 'package:efin/core/theme/app_sizes.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/utils/formatters/percent_input_formatter.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/utils/formatters/range_input_formatter.dart';
import 'package:efin/core/utils/parsers/string_to_scaled_int.dart';
import 'package:efin/shared/widgets/app_form_field_controller.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:efin/shared/widgets/controls/app_input.dart';
import 'package:flutter/material.dart';

class FundShareRow extends StatelessWidget {
  const FundShareRow({
    super.key,
    required this.fundName,
    required this.controller,
    this.isHighlighted = false,
    this.onChanged,
  });

  final String fundName;
  final AppFormFieldController controller;
  final bool isHighlighted;
  final Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s8,
        horizontal: AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: isHighlighted ? colors.primary : colors.surfaceDefault,
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          Expanded(child: AppText(fundName, style: AppTypography.textBodyBold)),
          SizedBox(
            width: AppSizes.fundShareInputWidth,
            child: AppInput(
              hintText: '0,00',
              suffixText: '%',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                PercentInputFormatter(),
                RangeInputFormatter(max: 100),
              ],
              lostFocusFormatter: (s) => IntFormatting.format(s.toScaledInt() ?? 0),
              controller: controller,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
