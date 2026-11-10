import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_icons.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/auth/presentation/widgets/legal_consent_dialog.dart';
import 'package:fintuck/features/funds/domain/fund_seeds.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class SignInButton extends ConsumerStatefulWidget {
  const SignInButton({super.key, this.onSuccess});
  final VoidCallback? onSuccess;

  @override
  ConsumerState<SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends ConsumerState<SignInButton> {
  bool _loading = false;

  Future<void> _onPressed() async {
    setState(() => _loading = true);

    await LegalConsentDialog.show(context, () async {
      final authRepo = ref.read(authRepositoryProvider);
      final result = await authRepo.signInWithGoogle(
        initialFunds: FundSeeds.all(context.l10n),
      );

      if (!mounted) return;
      if (result.isSuccess) widget.onSuccess?.call();
    });

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _loading ? null : _onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.colors.surfaceAuthButton,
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
                ? context.l10n.authGoogleSignInLoading
                : context.l10n.authGoogleSignInButton,
            color: _loading
                ? context.colors.textPrimary
                : context.colors.textInverse,
            style: AppTypography.button,
          ),
        ],
      ),
    );
  }
}
