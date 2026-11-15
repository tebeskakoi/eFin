import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/features/accounts/presentation/widgets/create_account_form.dart';
import 'package:fintuck/features/onboarding/presentation/widgets/onboarding_layout.dart';
import 'package:flutter/material.dart';

class AccountOnboardingScreen extends StatelessWidget {
  const AccountOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      bottomContent: CreateAccountForm(
        title: context.l10n.accountOnboardingTitle,
        description: context.l10n.accountOnboardingDescription,
      ),
    );
  }
}
