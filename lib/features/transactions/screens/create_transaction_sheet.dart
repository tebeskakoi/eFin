import 'dart:async';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/formatters/amount_input_formatter.dart';
import 'package:efin/core/result.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:efin/shared/widgets/app_segmented_control.dart';
import 'package:efin/shared/widgets/fund_choice.dart';
import 'package:efin/shared/widgets/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateTransactionSheet extends ConsumerStatefulWidget {
  const CreateTransactionSheet({super.key});

  @override
  ConsumerState<CreateTransactionSheet> createState() =>
      _CreateTransactionSheetState();
}

class _CreateTransactionSheetState
    extends ConsumerState<CreateTransactionSheet> {
  final _amountController = TextEditingController();
  final _amountFocus = FocusNode();
  String? _amountError;
  List<Fund>? _funds;
  Fund? _selectedFund;

  TransactionType _type = TransactionType.expense;

  @override
  void initState() {
    super.initState();
    _amountFocus.addListener(_onAmountFocusChange);
    _amountController.addListener(() => setState(() => {}));
    unawaited(_getFunds());
  }

  @override
  void dispose() {
    _amountFocus.removeListener(_onAmountFocusChange);
    _amountFocus.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _getFunds() async {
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
    if (_selectedFund == null && _type != TransactionType.income) return;

    final Map<String, int> divisionByFunds = {};
    if (_selectedFund != null) {
      divisionByFunds.addAll({_selectedFund!.uuid: 10000});
    } else {
      if (_funds == null) return;
      for (final fund in _funds!) {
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

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(child: _buildForm());
  }

  Widget _buildForm() {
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
                FundChoice(
                  onChoice: (fund) => setState(() => _selectedFund = fund),
                  transactionType: _type,
                  amount: _parseAmount(_amountController.text) ?? 0,
                  funds: _funds ?? [],
                  selectedFund: _selectedFund,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ElevatedButton(onPressed: _onCreate, child: const Text('Создать')),
      ],
    );
  }
}
