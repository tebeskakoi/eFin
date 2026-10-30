import 'package:fintuck/features/auth/presentation/sheets/auth_sheet_content.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:flutter/material.dart';

class AuthSheet extends StatelessWidget {
  const AuthSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(
      child: AuthSheetContent(
        onSignInSuccess: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
    );
  }
}
