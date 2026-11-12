import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/features/accounts/data/account_repository.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditAccountSheet extends ConsumerStatefulWidget {
  const EditAccountSheet(this.account, {super.key});

  final EnrichedAccount account;

  @override
  ConsumerState<EditAccountSheet> createState() => _EditAccountSheetState();
}

class _EditAccountSheetState extends ConsumerState<EditAccountSheet> {
  final _nameController = AppFormFieldController();
  final _bankNameController = AppFormFieldController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.account.name ?? '';
    _bankNameController.text = widget.account.bankName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  bool get _canSave => _nameController.text.trim().isNotEmpty && !_isSubmitting;

  Future<void> _onSave() async {
    if (!_canSave) return;
    setState(() => _isSubmitting = true);

    final name = _nameController.text.trim();
    final bankName = widget.account.type == AccountType.debit
        ? _bankNameController.text.trim()
        : null;

    final repo = ref.read(accountRepositoryProvider);

    final result = await repo.edit(
      widget.account.uuid,
      name: name,
      bankName: bankName,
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
        title: l10n.accountEditTitle,
        action: ListenableBuilder(
          listenable: _nameController,
          builder: (_, _) =>
              AppButton(l10n.accountEditButton, _canSave ? _onSave : null),
        ),
        children: [
          AppFormField(
            label: l10n.accountNameLabel,
            controller: _nameController,
            hintText: l10n.accountNameHint,
            maxLength: AccountConstants.maxNameLength,
          ),
          if (widget.account.type == AccountType.debit)
            AppFormField(
              label: l10n.accountBankNameLabel,
              controller: _bankNameController,
              hintText: l10n.accountBankNameHint,
              maxLength: AccountConstants.maxBankNameLength,
            ),
        ],
      ),
    );
  }
}
