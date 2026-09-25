import 'dart:math';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/formatters/amount_input_formatter.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:efin/shared/widgets/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateTransactionSheet extends ConsumerStatefulWidget {
  const CreateTransactionSheet({super.key});

  @override
  ConsumerState<CreateTransactionSheet> createState() => _CreateTransactionSheetState();
}

class _CreateTransactionSheetState extends ConsumerState<CreateTransactionSheet> {
  final _amountController = TextEditingController();
  final _amountFocus = FocusNode();
  String? _amountError;

  TransactionType _type = TransactionType.expense;

  @override
  void initState() {
    super.initState();
    _amountFocus.addListener(_onAmountFocusChange);
  }

  @override
  void dispose() {
    _amountFocus.removeListener(_onAmountFocusChange);
    _amountFocus.dispose();
    _amountController.dispose();
    super.dispose();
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
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    final normalized = trimmed.replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null || value < 0.01) return null;

    return (value * 100).round();
  }

  String _formatAmount(int value) {
    final integer = value ~/ 100;
    final decimals = value % 100;
    return '$integer,${decimals.toString().padLeft(2, '0')}';
  }

  Future<void> _onCreate() async {
    final amount = _parseAmount(_amountController.text);
    if (amount == null) {
      setState(() => _amountError = 'Введите положительную сумму');
      return;
    }

    final error = await ref.read(transactionRepositoryProvider).create(
          txType: _type,
          amount: amount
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
    final maxHeight = MediaQuery.of(context).size.height * 0.85;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final bottomInset = max(0.0, keyboardHeight - AppSpacing.s4);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.only(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            bottom: AppSpacing.s8
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: _buildForm(),
          ),
        ),
      ),
    );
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [AmountInputFormatter()],
                  errorText: _amountError,
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ElevatedButton(
          onPressed: _onCreate,
          child: const Text('Создать'),
        ),
      ],
    );
  }
}