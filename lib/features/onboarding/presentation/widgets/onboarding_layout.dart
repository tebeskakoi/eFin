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
    required this.bottomContent,
    this.body,
    this.onSkip,
  });

  final Widget bottomContent;
  final Widget? body;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: context.colors.primary,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s24,
                  horizontal: AppSpacing.s16,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AppText(
                      context.l10n.appTitle,
                      style: AppTypography.textBodyLargeBold,
                      color: context.colors.onPrimary,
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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (body != null)
                          Expanded(
                            child: Align(
                              alignment: Alignment.center,
                              child: body,
                            ),
                          ),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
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
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
