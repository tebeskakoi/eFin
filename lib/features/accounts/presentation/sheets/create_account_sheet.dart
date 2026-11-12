import 'dart:async';

import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/amount_input_formatter.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/parsers/scaled_int_parser.dart';
import 'package:fintuck/features/accounts/data/account_repository.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:fintuck/shared/widgets/composite/app_segmented_control.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateAccountSheet extends ConsumerStatefulWidget {
  const CreateAccountSheet({super.key});

  @override
  ConsumerState<CreateAccountSheet> createState() => _CreateAccountSheetState();
}

class _CreateAccountSheetState extends ConsumerState<CreateAccountSheet> {
  final _nameController = AppFormFieldController();
  final _bankNameController = AppFormFieldController();
  final _initialBalanceController = AppFormFieldController();

  AccountType _type = AccountType.debit;
  bool _isSubmitting = false;

  bool get _canCreate {
    return _nameController.text.trim().isNotEmpty && !_isSubmitting;
  }

  Future<void> _onCreate() async {
    if (!_canCreate) return;
    setState(() => _isSubmitting = true);

    final type = _type;
    final name = _nameController.text.trim();
    final bankName = _type == AccountType.debit
        ? _bankNameController.text.trim()
        : null;
    final initialBalance = _initialBalanceController.text.toScaledInt() ?? 0;

    final repo = ref.read(accountRepositoryProvider);

    final result = await repo.create(
      accountType: type,
      name: name,
      bankName: bankName,
      initialBalance: initialBalance,
    );

    if (!mounted) return;

    if (result.isFailure) {
      setState(() => _isSubmitting = false);
      return debugPrint(result.errorOrNull.toString());
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ModalFormSheet(
      child: SheetLayout(
        title: l10n.accountCreateTitle,
        description: l10n.accountCreateLimit(AccountConstants.maxAccounts),
        action: ListenableBuilder(
          listenable: _nameController,
          builder: (_, _) => AppButton(
            l10n.accountCreateButton,
            _canCreate ? _onCreate : null,
          ),
        ),
        children: [
          AppSegmentedControl(
            segments: {
              AccountType.debit: l10n.accountTypeDebit,
              AccountType.cash: l10n.accountTypeCash,
            },
            activeSegment: _type,
            onSelectionChanged: (value) => setState(() => _type = value),
          ),
          AppFormField(
            label: l10n.accountNameLabel,
            controller: _nameController,
            hintText: l10n.accountNameHint,
            maxLength: AccountConstants.maxNameLength,
          ),
          if (_type == AccountType.debit)
            AppFormField(
              label: l10n.accountBankNameLabel,
              controller: _bankNameController,
              hintText: l10n.accountBankNameHint,
              maxLength: AccountConstants.maxBankNameLength,
            ),
          AppFormField(
            label: l10n.accountInitialBalanceLabel,
            description: l10n.accountInitialBalanceDescription,
            controller: _initialBalanceController,
            hintText: l10n.accountInitialBalanceHint,
            suffixText: '₽',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [AmountInputFormatter()],
            lostFocusFormatter: (s) => NumberFormatting.format(
              s.toScaledInt() ?? 0,
              useGrouping: false,
            ),
          ),
        ],
      ),
    );
  }
}
