import 'package:efin/core/utils/formatters/percent_input_formatter.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:flutter/material.dart';

class FundEditPercentCard extends StatelessWidget {
  final String fundName;
  final bool isHighlighted;
  final TextEditingController controller;
  final FocusNode? focusNode;

  const FundEditPercentCard({
    super.key,
    required this.fundName,
    required this.controller,
    this.focusNode,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.s12,
        horizontal: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: isHighlighted ? colors.primary : colors.surfaceDefault,
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          Expanded(
            child: Text(
              fundName,
              style: AppTypography.textBodyBold,
              maxLines: 1,
            ),
          ),
          SizedBox(
            width: 120,
            child: AppInput(
              hintText: '0,00',
              suffixText: '%',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [PercentInputFormatter()],
              controller: controller,
              focusNode: focusNode,
            ),
          ),
        ],
      ),
    );
  }
}
