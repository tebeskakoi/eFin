import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/features/auth/presentation/widgets/sign_in_button.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
import 'package:flutter/material.dart';

class AuthSheetContent extends StatelessWidget {
  const AuthSheetContent({super.key, this.onSignInSuccess});
  final VoidCallback? onSignInSuccess;

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: context.l10n.onboardingAuthTitle,
      description: context.l10n.onboardingAuthDescription,
      children: [SignInButton(onSuccess: onSignInSuccess)],
    );
  }
}
