import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_icons.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/funds/domain/fund_seeds.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

class SignInButton extends ConsumerStatefulWidget {
  const SignInButton({super.key});

  @override
  ConsumerState<SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends ConsumerState<SignInButton> {
  bool _loading = false;

  Future<void> _onPressed() async {
    setState(() => _loading = true);

    final authRepo = ref.read(authRepositoryProvider);
    final l10n = AppLocalizations.of(context);

    await authRepo.signInWithGoogle(initialFunds: FundSeeds.all(l10n));

    if (!mounted) return;
    context.go(AppRoute.home.path);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return ElevatedButton(
      onPressed: _loading ? null : _onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.surfaceAuthButton,
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s16,
          horizontal: AppSpacing.s24,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentGeometry.centerStart,
            child: SvgPicture.asset(
              AppIcons.google,
              width: AppSizes.sIconSize,
              height: AppSizes.sIconSize,
            ),
          ),
          AppText(
            _loading
                ? l10n.authGoogleSignInLoading
                : l10n.authGoogleSignInButton,
            color: _loading ? colors.textPrimary : colors.textInverse,
            style: AppTypography.button,
          ),
        ],
      ),
    );
  }
}
