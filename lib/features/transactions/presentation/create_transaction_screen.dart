import 'dart:async';

import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/amount_input_formatter.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/parsers/scaled_int_parser.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/accounts/data/accounts_list_provider.dart'
    show accountsListProvider;
import 'package:fintuck/features/accounts/presentation/widgets/account_selector.dart';
import 'package:fintuck/features/categories/data/category_repository.dart';
import 'package:fintuck/features/categories/domain/category_constants.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/funds/presentation/widgets/fund_choice.dart';
import 'package:fintuck/features/transactions/data/transaction_repository.dart';
import 'package:fintuck/features/transactions/domain/transaction_constants.dart';
import 'package:fintuck/features/transactions/presentation/sheets/transaction_distribution_sheet.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/composite/app_date_time_field.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:fintuck/shared/widgets/composite/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CreateTransactionScreen extends ConsumerStatefulWidget {
  const CreateTransactionScreen({super.key});

  @override
  ConsumerState<CreateTransactionScreen> createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState
    extends ConsumerState<CreateTransactionScreen> {
  final _amountController = AppFormFieldController();
  final _counterpartyController = AppFormFieldController();
  final _categoryController = AppFormFieldController();

  TransactionType _type = TransactionType.expense;
  String? _selectedAccountUuid;
  Fund? _selectedFund;
  DateTime? _date;
  bool _isSubmitting = false;

  List<EnrichedAccount> _existingAccounts = [];
  List<EnrichedFund> _existingFunds = [];
  List<Category> _existingCategories = [];
  final Map<String, int> _distributionFunds = {};

  @override
  void initState() {
    super.initState();
    unawaited(_loadInitialData());
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final fundRepo = ref.read(fundRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);

    final accountsResult = await ref.read(accountsListProvider.future);

    final fundsResult = await fundRepo.getAll(fields: [FundField.balance]);
    final categoriesResult = await categoryRepo.getAll(limit: 500);

    if (fundsResult.isFailure) debugPrint(fundsResult.errorOrNull.toString());
    if (categoriesResult.isFailure) {
      debugPrint(categoriesResult.errorOrNull.toString());
    }

    _existingAccounts = accountsResult.getOrElse((_) => []);
    _existingFunds = fundsResult.getOrElse((_) => []);
    _existingCategories = categoriesResult.getOrElse((_) => [])
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

    if (_existingAccounts.isNotEmpty) {
      _selectedAccountUuid ??= _existingAccounts.first.uuid;
    }

    if (mounted) setState(() {});
  }

  Future<void> _onCreate() async {
    if (_isSubmitting || _selectedAccountUuid == null) return;
    setState(() => _isSubmitting = true);

    final type = _type;
    final accountUuid = _selectedAccountUuid!;
    final amount = _amountController.text.toScaledInt() ?? 0;
    final counterparty = _counterpartyController.text;
    final category = _categoryController.text;
    final txDateTime = _date;

    Map<String, int> divisionByFunds;
    if (_selectedFund != null) {
      divisionByFunds = {_selectedFund!.uuid: FundConstants.totalPercent};
    } else if (_distributionFunds.isNotEmpty) {
      divisionByFunds = _distributionFunds;
    } else {
      divisionByFunds = {
        for (final fund in _existingFunds) fund.uuid: fund.distributionPercent,
      };
    }

    final repo = ref.read(transactionRepositoryProvider);
    final result = await repo.create(
      transactionType: type,
      accountUuid: accountUuid,
      amount: amount,
      divisionByFunds: divisionByFunds,
      counterparty: counterparty,
      category: category,
      date: txDateTime,
    );
    if (result.isFailure) {
      setState(() => _isSubmitting = false);
      return debugPrint(result.errorOrNull.toString());
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  bool get _canCreate {
    final hasAccount = _selectedAccountUuid != null;
    final hasAmount = (_amountController.text.toScaledInt() ?? 0) > 0;
    final hasDestination =
        _selectedFund != null ||
        _type == TransactionType.income ||
        _distributionFunds.isNotEmpty;
    return hasAccount && hasAmount && hasDestination && !_isSubmitting;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          leadingWidth: AppSizes.appBarLeadingWidth,
          leading: AppIconButton(onTap: context.pop, icon: Icons.clear_rounded),
          title: AppText(l10n.transactionFormCreateTitle, style: AppTypography.textH2),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            top: AppSpacing.s16,
            bottom: AppSpacing.s128,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              AppSegmentedControl(
                segments: {
                  TransactionType.expense: l10n.transactionFormTypeExpense,
                  TransactionType.income: l10n.transactionFormTypeIncome,
                },
                activeSegment: _type,
                onSelectionChanged: (value) => setState(() => _type = value),
              ),
              AccountSelector(
                accounts: _existingAccounts,
                selectedUuid: _selectedAccountUuid,
                onAccountSelected: (account) {
                  setState(() => _selectedAccountUuid = account.uuid);
                },
              ),
              AppFormField(
                label: l10n.transactionFormAmountLabel,
                controller: _amountController,
                hintText: l10n.transactionFormAmountHint,
                suffixText: '₽',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [AmountInputFormatter()],
                lostFocusFormatter: (s) =>
                    NumberFormatting.format(s.toScaledInt() ?? 0, useGrouping: false),
              ),
              AppFormField(
                label: l10n.transactionFormCounterpartyLabel,
                description: l10n.transactionFormCounterpartyDescription,
                controller: _counterpartyController,
                hintText: l10n.transactionFormCounterpartyHint,
                maxLength: TransactionConstants.maxCounterpartyLength,
              ),
              ListenableBuilder(
                listenable: Listenable.merge([_amountController]),
                builder: (_, _) {
                  return FundChoice(
                    transactionType: _type,
                    amount: _amountController.text.toScaledInt() ?? 0,
                    onChoice: (fund) => setState(() => _selectedFund = fund),
                    onTapDistributeFunds: _onDistributeFunds,
                    funds: _existingFunds,
                    selectedFund: _selectedFund,
                    distributionFunds: _distributionFunds,
                  );
                },
              ),
              AppFormField(
                label: l10n.transactionFormCategoryLabel,
                hintText: l10n.transactionFormCategoryHint,
                maxLength: CategoryConstants.maxNameLength,
                controller: _categoryController,
                fastInputChips: _existingCategories.map((c) => c.name).toList(),
              ),
              AppDateTimeField(onDateChanged: (dateTime) => _date = dateTime),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(
            right: AppSpacing.s16,
            left: AppSpacing.s16,
            top: AppSpacing.s16,
            bottom: AppSpacing.s32,
          ),
          decoration: BoxDecoration(
            color: context.colors.background,
          ),
          child: ListenableBuilder(
            listenable: _amountController,
            builder: (_, _) => AppButton(
              l10n.transactionFormCreateButton,
              _canCreate ? _onCreate : null,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onDistributeFunds() async {
    final result = await context.showAppBottomSheet<Map<String, int>>(
      (_) => TransactionDistributionSheet(
        funds: _existingFunds,
        initialDistribution: _distributionFunds,
      ),
    );
    if (!mounted || result == null) return;

    setState(() {
      _distributionFunds
        ..clear()
        ..addAll(result);
      _selectedFund = null;
    });
  }
}
