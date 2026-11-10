import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AppAlertDialog extends StatefulWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.firstButtonBuilder,
    required this.secondButtonBuilder,
    this.showDontAskAgain = false,
  });

  final String title;
  final String content;
  final bool showDontAskAgain;
  final Widget Function(bool dontAskAgain) firstButtonBuilder;
  final Widget Function(bool dontAskAgain) secondButtonBuilder;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    required Widget Function(bool dontAskAgain) firstButtonBuilder,
    required Widget Function(bool dontAskAgain) secondButtonBuilder,
    bool showDontAskAgain = false,
  }) {
    return showDialog(
      context: context,
      builder: (context) {
        return AppAlertDialog(
          title: title,
          content: content,
          firstButtonBuilder: firstButtonBuilder,
          secondButtonBuilder: secondButtonBuilder,
          showDontAskAgain: showDontAskAgain,
        );
      },
    );
  }

  @override
  State<AppAlertDialog> createState() => _AppAlertDialogState();
}

class _AppAlertDialogState extends State<AppAlertDialog> {
  bool _dontAskAgain = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText(
              widget.title,
              style: AppTypography.textH4,
              overflow: TextOverflow.fade,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppText(
              widget.content,
              style: AppTypography.textBodySmall,
              overflow: TextOverflow.fade,
              parseLinks: true,
            ),
            const SizedBox(height: AppSpacing.s16),

            if (widget.showDontAskAgain) ...[
              InkWell(
                onTap: () => setState(() => _dontAskAgain = !_dontAskAgain),
                borderRadius: AppRadii.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s8,
                    horizontal: AppSpacing.s4,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        height: AppSizes.xsIconSize,
                        width: AppSizes.xsIconSize,
                        child: Checkbox(
                          value: _dontAskAgain,
                          onChanged: (val) =>
                              setState(() => _dontAskAgain = val ?? false),
                          activeColor: context.colors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.xsm),
                          ),
                          side: BorderSide(color: context.colors.textSecondary),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: AppText(
                          context.l10n.commonDontAskAgain,
                          style: AppTypography.textBodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
            ],

            Row(
              spacing: AppSpacing.s8,
              children: [
                widget.firstButtonBuilder(_dontAskAgain),
                widget.secondButtonBuilder(_dontAskAgain),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
