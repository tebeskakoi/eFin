import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_images.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet_content.dart';
import 'package:fintuck/features/funds/domain/fund_seeds.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_chip.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isPending = false;

  Future<void> _onContinueOffline() async {
    if (_isPending) return;
    setState(() => _isPending = true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .continueOffline(
            initialFunds: FundSeeds.all(AppLocalizations.of(context)),
          );
      if (!mounted) return;
      if (result.isSuccess || result.errorOrNull is ActiveUserAlreadyExists) {
        context.go(AppRoute.home.path);
      }
    } finally {
      if (mounted) setState(() => _isPending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Scaffold(
      backgroundColor: colors.primary,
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
                    l10n.appTitle,
                    style: AppTypography.textBodyLargeBold,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppChip(
                      l10n.onboardingAuthSkipButton,
                      onSelected: _isPending
                          ? (_) {}
                          : (_) => _onContinueOffline(),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s32),
                child: Image.asset(
                  AppImages.onboardingAuth,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.s32,
                horizontal: AppSpacing.s16,
              ),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
              ),
              child: AuthSheetContent(
                onSignInSuccess: () => context.go(AppRoute.home.path),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
