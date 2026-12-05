import 'dart:async';

import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/onboarding_events.dart';
import 'package:fintuck/core/enums/onboarding_step.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/funds/presentation/widgets/fund_card.dart';
import 'package:fintuck/features/onboarding/presentation/widgets/onboarding_layout.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/base/app_icon_container.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FundsOnboardingScreen extends StatelessWidget {
  const FundsOnboardingScreen({super.key, this.isFromOnboarding = false});

  final bool isFromOnboarding;

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      body: const _IncomeVisualization(),
      bottomContent: _FeaturesBottomContent(isFromOnboarding: isFromOnboarding),
    );
  }
}

class _IncomeVisualization extends StatelessWidget {
  const _IncomeVisualization();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final now = DateTime.now();
    final mockHousing = EnrichedFund(
      Fund(
        uuid: '',
        workspaceUuid: '',
        name: l10n.onboardingFundsExampleFundHousing,
        distributionPercent: 6000,
        createdAt: now,
        updatedAt: now,
      ),
      balance: 600000,
    );
    final mockFood = EnrichedFund(
      Fund(
        uuid: '',
        workspaceUuid: '',
        name: l10n.onboardingFundsExampleFundFood,
        distributionPercent: 4000,
        createdAt: now,
        updatedAt: now,
      ),
      balance: 400000,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            l10n.onboardingFundsExampleIncomeLabel,
            style: AppTypography.textCaption,
            color: context.colors.onPrimary,
            textAlign: TextAlign.center,
          ),
          AppText(
            '+${NumberFormatting.format(mockHousing.balance! + mockFood.balance!)} ₽',
            style: AppTypography.numberHero,
            color: context.colors.onPrimary,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s16),

          _PercentageBar(
            mockHousing.distributionPercent,
            mockFood.distributionPercent,
          ),

          const SizedBox(height: AppSpacing.s8),

          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(child: FundCard(mockHousing)),
              Expanded(child: FundCard(mockFood)),
            ],
          ),

          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s64),
            child: AppText(
              l10n.onboardingFundsSumRule,
              style: AppTypography.textBodySmall,
              color: context.colors.overlayBlack50,
              textAlign: TextAlign.center,
              overflow: TextOverflow.fade,
            ),
          ),
        ],
      ),
    );
  }
}

class _PercentageBar extends StatelessWidget {
  const _PercentageBar(this.firstShare, this.secondShare);

  final int firstShare;
  final int secondShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        _BarSegment(
          share: firstShare,
          backgroundColor: context.colors.backgroundInverse,
          textColor: context.colors.textInverse,
        ),
        _BarSegment(
          share: secondShare,
          backgroundColor: context.colors.background,
          textColor: context.colors.textPrimary,
        ),
      ],
    );
  }
}

class _BarSegment extends StatelessWidget {
  const _BarSegment({
    required this.share,
    required this.backgroundColor,
    required this.textColor,
  });

  final int share;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: share,
      child: Container(
        height: AppSizes.percentageBarHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadii.smAll,
        ),
        child: AppText(
          '${NumberFormatting.format(share)}%',
          style: AppTypography.textCaptionBold,
          color: textColor,
        ),
      ),
    );
  }
}

class _FeaturesBottomContent extends ConsumerWidget {
  const _FeaturesBottomContent({required this.isFromOnboarding});

  final bool isFromOnboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final features = [
      (Icons.create_rounded, l10n.onboardingFundsFeatureCreate),
      (Icons.account_balance_rounded, l10n.onboardingFundsFeatureSpend),
      (Icons.sync_alt_rounded, l10n.onboardingFundsFeatureDistribute),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(l10n.onboardingFundsTitle, style: AppTypography.textH1),
        const SizedBox(height: AppSpacing.s4),
        AppText(l10n.onboardingFundsDescription, overflow: TextOverflow.fade),
        const SizedBox(height: AppSpacing.s16),
        Column(
          spacing: AppSpacing.s16,
          children: features
              .map((f) => _FeatureRow(icon: f.$1, text: f.$2))
              .toList(),
        ),
        const SizedBox(height: AppSpacing.s32),
        AppButton(
          isFromOnboarding
              ? l10n.onboardingFundsContinueButton
              : l10n.onboardingFundsGotItButton,
          () async {
            if (isFromOnboarding) {
              unawaited(
                ref.read(analyticsProvider).track(const OnboardingCompleted()),
              );
              await ref
                  .read(userRepositoryProvider)
                  .completeOnboarding(OnboardingStep.funds);
              if (context.mounted) context.go(AppRoute.funds.path);
            } else {
              context.pop();
            }
          },
        ),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        AppIconContainer(icon: icon),
        Expanded(child: AppText(text, overflow: TextOverflow.fade)),
      ],
    );
  }
}
