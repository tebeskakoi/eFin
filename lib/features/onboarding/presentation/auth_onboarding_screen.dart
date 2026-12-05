import 'dart:async';

import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/onboarding_events.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_images.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet_content.dart';
import 'package:fintuck/features/auth/presentation/widgets/legal_consent_dialog.dart';
import 'package:fintuck/features/funds/domain/fund_seeds.dart';
import 'package:fintuck/features/onboarding/presentation/widgets/onboarding_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AuthOnboardingScreen extends ConsumerStatefulWidget {
  const AuthOnboardingScreen({super.key});

  @override
  ConsumerState<AuthOnboardingScreen> createState() =>
      _AuthOnboardingScreenState();
}

class _AuthOnboardingScreenState extends ConsumerState<AuthOnboardingScreen> {
  bool _isPending = false;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(analyticsProvider).track(const OnboardingStarted()));
  }

  Future<void> _onContinueOffline() async {
    if (_isPending) return;
    setState(() => _isPending = true);
    try {
      await LegalConsentDialog.show(context, () async {
        final result = await ref
            .read(authRepositoryProvider)
            .continueOffline(initialFunds: FundSeeds.all(context.l10n));
        if (!mounted) return;
        if (result.isSuccess || result.errorOrNull is ActiveUserAlreadyExists) {
          context.go(AppRoute.home.path);
        }
      });
    } finally {
      if (mounted) setState(() => _isPending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      onSkip: _isPending ? () {} : _onContinueOffline,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s32),
        child: Image.asset(AppImages.onboardingAuth, fit: BoxFit.contain),
      ),
      bottomContent: AuthSheetContent(
        onSignInSuccess: () => context.go(AppRoute.home.path),
      ),
    );
  }
}
