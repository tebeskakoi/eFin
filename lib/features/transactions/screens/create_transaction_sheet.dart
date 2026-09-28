import 'dart:async';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/formatters/amount_input_formatter.dart';
import 'package:efin/core/result.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:efin/data/local/models/category.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/funds/data/funds_list_provider.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:efin/shared/widgets/app_segmented_control.dart';
import 'package:efin/shared/widgets/categories_choice.dart';
import 'package:efin/shared/widgets/date_picker_calendar.dart';
import 'package:efin/shared/widgets/fund_choice.dart';
import 'package:efin/shared/widgets/fund_edit_percent_card.dart';
import 'package:efin/shared/widgets/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CreateTransactionViews {incomeAndExpenses, distributeFunds}

class CreateTransactionSheet extends ConsumerStatefulWidget {
  const CreateTransactionSheet({super.key});

  @override
  ConsumerState<CreateTransactionSheet> createState() =>
      _CreateTransactionSheetState();
}

class _CreateTransactionSheetState
    extends ConsumerState<CreateTransactionSheet> {
  static const _maxPercent = 100 * ScaledDecimal.scale;

  final _amountController = TextEditingController();
  final _amountFocus = FocusNode();
  String? _amountError;
  String? _counterpartyError;
  List<Fund>? _funds;
  List<Category>? _categories;
  final List<Fund> _destributionFunds = [];
  Fund? _selectedFund;
  CreateTransactionViews _currentView = CreateTransactionViews.incomeAndExpenses;

  TransactionType _type = TransactionType.expense;
  final Map<String, _ExistingFundPercentInput> _existingFundInputs = {};
  final _percentController = TextEditingController();
  final _counterpartyController = TextEditingController();
  final _categoriesInputController = TextEditingController();
  final _percentFocus = FocusNode();
  DateTime? _dateTimeTransaction;

  @override
  void initState() {
    super.initState();
    _amountFocus.addListener(_onAmountFocusChange);
    _percentController.addListener(_onPercentChanged);
    _percentFocus.addListener(_onPercentFocusChanged);
    _amountController.addListener(() => setState(() => {}));
    unawaited(_getFundsAndCategories());
  }

  @override
  void dispose() {
    _percentController.removeListener(_onPercentChanged);
    _percentController.dispose();
    _amountFocus.removeListener(_onAmountFocusChange);
    _amountFocus.dispose();
    _amountController.dispose();
    _percentFocus.removeListener(_onPercentFocusChanged);
    _percentFocus.dispose();

    _disposeExistingFundInputs();

    super.dispose();
  }

  void _onPercentFocusChanged() {
    if (!_percentFocus.hasFocus) {
      _formatAndSet(_percentController);
    }
  }

  void _disposeExistingFundInputs() {
    for (final input in _existingFundInputs.values) {
      input.dispose();
    }

    _existingFundInputs.clear();
  }

  void _formatAndSet(TextEditingController controller) {
    final parsed = _parsePercent(controller.text);
    if (parsed == null) return;
    final formatted = ScaledDecimal.format(parsed);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void _onPercentChanged() {
    if (mounted) setState(() {});
  }

  int? _parsePercent(String text) {
    return ScaledDecimal.parse(text, emptyValue: 0, minimum: 0, maximum: 100);
  }

  Future<void> _getFundsAndCategories() async {
    final repo = ref.read(fundRepositoryProvider);
    final result = await repo.get(includeBalance: true);
    switch (result) {
      case Success(value: final successFunds):
        if (!mounted) return;
        setState(() => _funds = successFunds);
      case Failure():
        if (!mounted) return;
        setState(() => _funds = []);
    }

    for (final fund in _funds!) {
      _existingFundInputs[fund.uuid] = _ExistingFundPercentInput(
        onChanged: _onPercentChanged,
      );
    }

    final repoCat = ref.read(transactionRepositoryProvider);
    final resultCat = await repoCat.getCategories(limit: 5);
    switch (resultCat) {
      case Success(value: final succesCategories):
        if (!mounted) return;
        setState(() => _categories = succesCategories);
      case Failure():
        if (!mounted) return;
        setState(() => _categories = []);
    }
  }

  void _onAmountFocusChange() {
    if (!_amountFocus.hasFocus) {
      _formatAmountOnBlur();
    }
  }

  void _formatAmountOnBlur() {
    final parsed = _parseAmount(_amountController.text);
    if (parsed == null) return;

    final formatted = _formatAmount(parsed);
    _amountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  int? _parseAmount(String text) {
    return ScaledDecimal.parse(text, minimum: 0.01);
  }

  String _formatAmount(int value) => ScaledDecimal.format(value);

  Future<void> _onCreate() async {
    final amount = _parseAmount(_amountController.text);
    if (amount == null) {
      setState(() => _amountError = 'Введите положительную сумму');
      return;
    }
    if (_counterpartyController.text.isEmpty) {
      setState(() => _counterpartyError = 'Введите контрагента');
      return;
    }
    if (_selectedFund == null && _type != TransactionType.income && _destributionFunds.isEmpty) return;

    final Map<String, int> divisionByFunds = {};
    if (_selectedFund != null) {
      divisionByFunds.addAll({_selectedFund!.uuid: 10000});
    } else if (_destributionFunds.isEmpty) {
      if (_funds == null) return;
      for (final fund in _funds!) {
        if (fund.distributionPercent > 0) {
          divisionByFunds.addAll({fund.uuid: fund.distributionPercent});
        }
      }
    } else {
      for (final fund in _destributionFunds) {
        if (fund.distributionPercent > 0) {
          divisionByFunds.addAll({fund.uuid: fund.distributionPercent});
        }
      }
    }

    final error = await ref
        .read(transactionRepositoryProvider)
        .create(
          txType: _type,
          amount: amount,
          divisionByFunds: divisionByFunds,
          date: _dateTimeTransaction ?? DateTime.now(),
          counterparty: _counterpartyController.text,
          category: _categoriesInputController.text.isEmpty ? null : _categoriesInputController.text,
        );

    if (!mounted) return;

    if (error == TransactionError.amountLessZero) {
      setState(() => _amountError = 'Введите положительную сумму');
      return;
    }
    if (error == TransactionError.amountTooLarge) {
      setState(
        () => _amountError = 'Сумма не может быть больше 999 999 999 999,99',
      );
      return;
    }
    if (error != null) return;

    ref.invalidate(totalBalanceProvider);
    ref.invalidate(fundsListProvider);
    ref.invalidate(transactionsListProvider);
    Navigator.of(context).pop();
  }

  Future<void> _onSave() async {
    _destributionFunds.clear();
    for (final fund in _funds!) {
      final input = _existingFundInputs[fund.uuid]!;
      final parsed = _parsePercent(input.controller.text);
      if (parsed == null) return;
      _destributionFunds.add(fund.copyWith(distributionPercent: parsed));
    }

    setState(() => _currentView = CreateTransactionViews.incomeAndExpenses);
  }

  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(
      child: _currentView == CreateTransactionViews.incomeAndExpenses
          ? KeyedSubtree(
            key: const ValueKey('view-income-expenses'),
            child: _buildIncomeAndExpenses(),
          )
          : KeyedSubtree(
            key: const ValueKey('view-distribute-funds'),
            child: _buildDistributeFunds(),
          ),
    );
  }

  Widget _buildIncomeAndExpenses() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Создание операции', style: AppTypography.textH1),
        const SizedBox(height: AppSpacing.s3),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s4,
              children: [
                AppSegmentedControl(
                  segments: const {
                    TransactionType.expense: 'Расход',
                    TransactionType.income: 'Доход',
                  },
                  activeSegment: _type,
                  onSelectionChanged: (value) => setState(() => _type = value),
                ),
                AppInput(
                  label: 'Сумма',
                  controller: _amountController,
                  focusNode: _amountFocus,
                  hintText: 'Введите число',
                  suffixText: '₽',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [AmountInputFormatter()],
                  errorText: _amountError,
                ),
                AppInput(
                  label: 'Контрагент',
                  description: 'В чью пользу был совершён расход. Это может быть организация или человек',
                  controller: _counterpartyController,
                  hintText: 'Введите текст',
                  errorText: _counterpartyError,
                ),
                FundChoice(
                  onChoice: (fund) => setState(() => _selectedFund = fund),
                  transactionType: _type,
                  amount: _parseAmount(_amountController.text) ?? 0,
                  onTapDistributeFunds: () => setState(() => _currentView = CreateTransactionViews.distributeFunds),
                  funds: _funds ?? [],
                  selectedFund: _selectedFund,
                  destributionFunds: _destributionFunds,
                ),
                CategoriesChoice(
                  controller: _categoriesInputController,
                  latestCategories: _categories ?? [],
                ),
                DatePickerCalendar(onDateChanged: (dateTime) => _dateTimeTransaction = dateTime),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ElevatedButton(onPressed: _onCreate, child: const Text('Создать')),
      ],
    );
  }

  Widget _buildDistributeFunds() {
    int sum = _parsePercent(_percentController.text) ?? 0;
    for (final fund in _funds!) {
      final input = _existingFundInputs[fund.uuid]!;
      final parsed = _parsePercent(input.controller.text);
      if (parsed != null) sum += parsed;
    }
    final sumValid = sum == _maxPercent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Деление по фондам', style: AppTypography.textH1),
        Text(
          'Здесь ты можешь поделить операцию по фондам на своё усмотрение. Не забывай, что сумма процентов всегда должна равняться 100,00%!',
          style: AppTypography.textBody,
        ),
        const SizedBox(height: AppSpacing.s3),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s4,
              children: [
                ..._funds!.map((fund) {
                  final input = _existingFundInputs[fund.uuid]!;
                  return FundEditPercentCard(
                    fundName: fund.name,
                    controller: input.controller,
                    focusNode: input.focusNode,
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ElevatedButton(
          onPressed: sumValid ? _onSave : null,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _ExistingFundPercentInput {
  _ExistingFundPercentInput({
    required this.onChanged,
  }) : controller = TextEditingController(),
       focusNode = FocusNode() {
         controller.addListener(onChanged);
         focusNode.addListener(_formatOnFocusLoss);
       }

  final VoidCallback onChanged;
  final TextEditingController controller;
  final FocusNode focusNode;

  void _formatOnFocusLoss() {
    if (focusNode.hasFocus) return;

    final value = ScaledDecimal.parse(
      controller.text,
      emptyValue: 0,
      minimum: 0,
      maximum: 100,
    );
    if (value == null) return;

    final formatted = ScaledDecimal.format(value);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void dispose() {
    controller.removeListener(onChanged);
    controller.dispose();
    focusNode.removeListener(_formatOnFocusLoss);
    focusNode.dispose();
  }
}
