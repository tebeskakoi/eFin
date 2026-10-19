import 'package:fintuck/features/auth/presentation/widgets/sign_in_button.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
import 'package:flutter/material.dart';

class AuthSheet extends StatelessWidget {
  const AuthSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ModalFormSheet(
      child: SheetLayout(
        title: l10n.onboardingAuthTitle,
        description: l10n.onboardingAuthDescription,
        action: const SignInButton(),
        children: [],
      ),
    );
  }
}
