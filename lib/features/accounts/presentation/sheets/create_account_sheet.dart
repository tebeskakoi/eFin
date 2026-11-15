import 'package:fintuck/features/accounts/presentation/widgets/create_account_form.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:flutter/material.dart';

class CreateAccountSheet extends StatelessWidget {
  const CreateAccountSheet({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModalFormSheet(child: CreateAccountForm());
}
