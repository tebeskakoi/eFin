import 'dart:async';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/utils/formatters/amount_input_formatter.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/utils/parsers/string_to_scaled_int.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/transactions/data/category_repository.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/shared/widgets/app_form_field_controller.dart';
import 'package:efin/shared/widgets/controls/app_form_field.dart';
import 'package:efin/shared/widgets/controls/app_segmented_control.dart';
import 'package:efin/shared/widgets/controls/app_date_time_field.dart';
import 'package:efin/features/funds/widgets/fund_choice.dart';
import 'package:efin/features/funds/widgets/fund_share_row.dart';
import 'package:efin/shared/widgets/base/modal_form_sheet.dart';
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
  static const _maxPercent = 100 * 100;

  final _amountController = AppFormFieldController();
  final _amountFocus = FocusNode();
  List<EnrichedFund>? _funds;
  List<Category>? _categories;
  final List<EnrichedFund> _destributionFunds = [];
  Fund? _selectedFund;
  CreateTransactionViews _currentView = CreateTransactionViews.incomeAndExpenses;

  TransactionType _type = TransactionType.expense;
  final Map<String, _ExistingFundPercentInput> _existingFundInputs = {};
  final _percentController = AppFormFieldController();
  final _counterpartyController = AppFormFieldController();
  final _categoriesInputController = AppFormFieldController();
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
    if (parsed == null || parsed < 0 || parsed > 10000) return;
    final formatted = parsed.format(useGrouping: false);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void _onPercentChanged() {
    if (mounted) setState(() {});
  }

  int? _parsePercent(String text) {
    return text.toScaledInt(emptyValue: 0);
  }

  Future<void> _getFundsAndCategories() async {
    final repo = ref.read(fundRepositoryProvider);

    final result = await repo.getAll(includeBalance: true);
    if (!mounted) return;
    setState(() => _funds = result.getOrElse((_) => []));

    for (final fund in _funds!) {
      _existingFundInputs[fund.uuid] = _ExistingFundPercentInput(
        onChanged: _onPercentChanged,
      );
    }

    final repoCat = ref.read(categoryRepositoryProvider);
    final resultCat = await repoCat.getAll(limit: 5);
    if (!mounted) return;
    setState(() => _categories = resultCat.getOrElse((_) => []));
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
    return text.toScaledInt(emptyValue: 0);
  }

  String _formatAmount(int value) => value.format(useGrouping: false);

  Future<void> _onCreate() async {
    final amount = _parseAmount(_amountController.text);
    if (amount == null || amount < 1) {
      _amountController.errorText = InvalidTransactionAmount().message ?? InvalidTransactionAmount().toString();
      return;
    }
    if (_counterpartyController.text.isEmpty) {
      _counterpartyController.errorText = EmptyTransactionCounterparty().message ?? EmptyTransactionCounterparty().toString();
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
          transactionType: _type,
          amount: amount,
          divisionByFunds: divisionByFunds,
          date: _dateTimeTransaction ?? DateTime.now(),
          counterparty: _counterpartyController.text,
          category: _categoriesInputController.text.isEmpty ? null : _categoriesInputController.text,
        );

    if (!mounted) return;

    if (error.errorOrNull is InvalidTransactionAmount) {
      _amountController.errorText = error.errorOrNull!.message ?? error.toString();
      return;
    }
    if (error.errorOrNull is TransactionAmountTooLarge) {
      _amountController.errorText = error.errorOrNull!.message ?? error.toString();
      return;
    }
    if (error.isFailure) return;

    ref.invalidate(totalBalanceProvider);
    ref.invalidate(transactionsListProvider);
    Navigator.of(context).pop();
  }

  Future<void> _onSave() async {
    _destributionFunds.clear();
    for (final fund in _funds!) {
      final input = _existingFundInputs[fund.uuid]!;
      final parsed = _parsePercent(input.controller.text);
      if (parsed == null) return;
      _destributionFunds.add(EnrichedFund(fund.copyWith(distributionPercent: parsed)));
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
        const SizedBox(height: AppSpacing.s12),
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
                AppFormField(
                  label: 'Сумма',
                  controller: _amountController,
                  hintText: 'Введите число',
                  suffixText: '₽',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [AmountInputFormatter()],
                ),
                AppFormField(
                  label: 'Контрагент',
                  description: 'В чью пользу был совершён расход. Это может быть организация или человек',
                  controller: _counterpartyController,
                  hintText: 'Введите текст',
                ),
                FundChoice(
                  onChoice: (fund) => setState(() => _selectedFund = fund),
                  transactionType: _type,
                  amount: _parseAmount(_amountController.text) ?? 0,
                  onTapDistributeFunds: () => setState(() => _currentView = CreateTransactionViews.distributeFunds),
                  funds: _funds ?? [],
                  selectedFund: _selectedFund,
                  distributionFunds: _destributionFunds,
                ),
                AppFormField(
                  label: 'Категория',
                  hintText: 'Введите текст',
                  maxLines: 1,
                  maxLength: 50,
                  controller: _categoriesInputController,
                  onChanged: (_) {
                    setState(() {});
                  },
                  fastInputChips: (_categories ?? []).map((c) => c.name).toList(),
                ),
                AppDateTimeField(onDateChanged: (dateTime) => _dateTimeTransaction = dateTime),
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
        const SizedBox(height: AppSpacing.s12),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s4,
              children: [
                ..._funds!.map((fund) {
                  final input = _existingFundInputs[fund.uuid]!;
                  return FundShareRow(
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
  }) : controller = AppFormFieldController(),
       focusNode = FocusNode() {
         controller.addListener(onChanged);
         focusNode.addListener(_formatOnFocusLoss);
       }

  final VoidCallback onChanged;
  final AppFormFieldController controller;
  final FocusNode focusNode;

  void _formatOnFocusLoss() {
    if (focusNode.hasFocus) return;

    final value = controller.text.toScaledInt(emptyValue: 0);
    if (value == null || value < 0 || value > 10000) return;

    final formatted = value.format(useGrouping: false);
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
