import 'dart:math';

import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_input.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/composite/app_chip_wrap.dart';
import 'package:fintuck/shared/widgets/composite/app_error_text.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppFormField extends StatelessWidget {
  const AppFormField({
    super.key,
    required this.controller,
    this.label,
    this.description,
    required this.hintText,
    this.suffixText,
    this.fastInputChips = const [],
    this.centered = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters = const [],
    this.lostFocusFormatter,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final AppFormFieldController controller;
  final String? label;
  final String? description;
  final String hintText;
  final String? suffixText;
  final List<String> fastInputChips;
  final bool centered;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter> inputFormatters;
  final String Function(String)? lostFocusFormatter;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final bool hasError = controller.errorText != null;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null)
              AppText(label!, style: AppTypography.textBodyLargeBold),
            if (description != null)
              AppText(
                description!,
                style: AppTypography.textBodySmall,
                color: colors.textSecondary,
                overflow: TextOverflow.clip,
              ),
            if (label != null || description != null)
              const SizedBox(height: AppSpacing.s12),

            AppInput(
              controller: controller,
              hintText: hintText,
              suffixText: suffixText,
              centered: centered,
              maxLines: maxLines,
              maxLength: maxLength,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              lostFocusFormatter: lostFocusFormatter,
              onChanged: onChanged,
              textInputAction: textInputAction,
            ),

            if (hasError) ...[
              const SizedBox(height: AppSpacing.s4),
              AppErrorText(text: controller.errorText),
            ],

            if (fastInputChips.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              AppChipWrap(
                chipNames: _sortChipsByLevenshtein(
                  controller.text,
                  fastInputChips,
                ).take(5).toList(),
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
      },
    );
  }

  int _levenshteinDistance(String s1, String s2) {
    final m = s1.length;
    final n = s2.length;
    final d = List.generate(m + 1, (i) => List.filled(n + 1, 0));

    for (var i = 0; i <= m; i++) {
      d[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      d[0][j] = j;
    }

    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        d[i][j] = [
          d[i - 1][j] + 1,
          d[i][j - 1] + 1,
          d[i - 1][j - 1] + cost,
        ].reduce(min);
      }
    }
    return d[m][n];
  }

  List<String> _sortChipsByLevenshtein(String query, List<String> chips) {
    if (query.isEmpty) return chips;
    final lowerQuery = query.toLowerCase();

    return chips.toList()..sort((a, b) {
      final scoreA = _levenshteinDistance(lowerQuery, a.toLowerCase());
      final scoreB = _levenshteinDistance(lowerQuery, b.toLowerCase());
      return scoreA.compareTo(scoreB);
    });
  }
}
