import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/presentation/widgets/sign_in_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class AuthSheetContent extends StatelessWidget {
  const AuthSheetContent({super.key, this.onSignInSuccess});
  final VoidCallback? onSignInSuccess;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText(context.l10n.onboardingAuthTitle, style: AppTypography.textH1),
        const SizedBox(height: AppSpacing.s4),
        AppText(
          context.l10n.onboardingAuthDescription,
          style: AppTypography.textBody,
          overflow: TextOverflow.fade,
        ),
        const SizedBox(height: AppSpacing.s24),
        SignInButton(onSuccess: onSignInSuccess),
      ],
    );
  }
}
