import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_chip.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.body,
    required this.bottomContent,
    this.onSkip,
  });

  final Widget body;
  final Widget bottomContent;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.s24,
                right: AppSpacing.s16,
                left: AppSpacing.s16,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AppText(
                    context.l10n.appTitle,
                    style: AppTypography.textBodyLargeBold,
                  ),
                  if (onSkip != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppChip(
                        context.l10n.onboardingSkipButton,
                        onSelected: (_) => onSkip!(),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: Align(
                alignment: Alignment.center,
                child: body,
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.s32,
                horizontal: AppSpacing.s16,
              ),
              decoration: BoxDecoration(
                color: context.colors.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
              ),
              child: bottomContent,
            ),
          ],
        ),
      ),
    );
  }
}
