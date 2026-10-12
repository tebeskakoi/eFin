import 'dart:async';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/utils/formatters/amount_input_formatter.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/utils/parsers/string_to_scaled_int.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/funds/fund_constants.dart';
import 'package:efin/features/transactions/data/category_repository.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/features/transactions/transaction_constants.dart';
import 'package:efin/shared/widgets/app_form_field_controller.dart';
import 'package:efin/shared/widgets/base/app_button.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:efin/shared/widgets/controls/app_form_field.dart';
import 'package:efin/shared/widgets/controls/app_segmented_control.dart';
import 'package:efin/shared/widgets/controls/app_date_time_field.dart';
import 'package:efin/features/funds/widgets/fund_choice.dart';
import 'package:efin/features/funds/widgets/fund_share_row.dart';
import 'package:efin/shared/widgets/base/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _Step {main, distribution}

class CreateTransactionSheet extends ConsumerStatefulWidget {
  const CreateTransactionSheet({super.key});

  @override
  ConsumerState<CreateTransactionSheet> createState() =>
      _CreateTransactionSheetState();
}

class _CreateTransactionSheetState
    extends ConsumerState<CreateTransactionSheet> {
  final _amountController = AppFormFieldController();
  final _counterpartyController = AppFormFieldController();
  final _categoryController = AppFormFieldController();
  final _percentControllers = <String, AppFormFieldController>{};

  TransactionType _type = TransactionType.expense;
  Fund? _selectedFund;
  DateTime? _date;
  _Step _step = _Step.main;

  List<EnrichedFund> _existingFunds = [];
  List<Category> _existingCategories = [];
  final Map<String, int> _destributionFunds = {};

  @override
  void initState() {
    super.initState();
    unawaited(_getFundsAndCategories());
  }

  @override
  void dispose() {
    for (final controller in _percentControllers.values) {
      controller.dispose();
    }
    _percentControllers.clear();
    super.dispose();
  }

  Future<void> _getFundsAndCategories() async {
    final fundRepo = ref.read(fundRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);

    final fundsResult = await fundRepo.getAll(includeBalance: true);
    final categoriesResult = await categoryRepo.getAll(limit: 500);

    if (fundsResult.isFailure) debugPrint(fundsResult.errorOrNull.toString());
    if (categoriesResult.isFailure) debugPrint(categoriesResult.errorOrNull.toString());

    _existingFunds = fundsResult.getOrElse((_) => []);
    _existingCategories = categoriesResult.getOrElse((_) => [])..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

    for (final fund in _existingFunds) {
      _percentControllers[fund.uuid] = AppFormFieldController();
    }

    if (mounted) setState(() {});
  }

  Future<void> _onCreate() async {
    final type = _type;
    final amount = _amountController.text.toScaledInt() ?? 0;
    final counterparty = _counterpartyController.text;
    final divisionByFunds = _selectedFund != null
        ? {_selectedFund!.uuid: FundConstants.totalPercent}
        : _destributionFunds;
    final category = _categoryController.text;
    final txDateTime = _date;

    final repo = ref.read(transactionRepositoryProvider);
    final result = await repo.create(
      transactionType: type,
      amount: amount,
      divisionByFunds: divisionByFunds,
      counterparty: counterparty.isNotEmpty ? counterparty : 'Неизвестно',
      category: category.isNotEmpty ? category : 'Неизвестно',
      date: txDateTime,
    );
    if (result.isFailure) return debugPrint(result.errorOrNull.toString());

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _onSave() async {
    _destributionFunds.clear();
    _selectedFund = null;
    for (final fund in _existingFunds) {
      final parsed = _percentControllers[fund.uuid]?.text.toScaledInt() ?? 0;
      if (parsed == 0) continue;
      _destributionFunds[fund.uuid] = parsed;
    }
    setState(() => _step = _Step.main);
  }

  bool get _canCreate {
    final hasAmount = (_amountController.text.toScaledInt() ?? 0) > 0;
    final hasDestination = _selectedFund != null || _destributionFunds.isNotEmpty;
    return hasAmount && hasDestination;
  }

  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(
      child: _step == _Step.main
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
        AppText('Создание операции', style: AppTypography.textH1),
        const SizedBox(height: AppSpacing.s12),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s16,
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
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [AmountInputFormatter()],
                  lostFocusFormatter: (s) => IntFormatting.format(s.toScaledInt() ?? 0, useGrouping: false),
                ),
                AppFormField(
                  label: 'Контрагент',
                  description: 'В чью пользу был совершён расход. Это может быть организация или человек',
                  controller: _counterpartyController,
                  hintText: 'Введите текст',
                  maxLength: TransactionConstants.maxCounterpartyLength,
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([_amountController]),
                  builder: (_, _) {
                    return FundChoice(
                      transactionType: _type,
                      amount: _amountController.text.toScaledInt() ?? 0,
                      onChoice: (fund) => setState(() => _selectedFund = fund),
                      onTapDistributeFunds: () => setState(() => _step = _Step.distribution),
                      funds: _existingFunds,
                      selectedFund: _selectedFund,
                      distributionFunds: _destributionFunds,
                    );
                  }
                ),
                AppFormField(
                  label: 'Категория',
                  hintText: 'Введите текст',
                  maxLength: TransactionConstants.maxCategoryLength,
                  controller: _categoryController,
                  fastInputChips: _existingCategories.map((c) => c.name).toList(),
                ),
                AppDateTimeField(onDateChanged: (dateTime) => _date = dateTime),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s32),
        ListenableBuilder(
          listenable: _amountController,
          builder: (_, _) => AppButton(
            'Создать',
            _canCreate ? _onCreate : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDistributeFunds() {
    final buttonListenables = <Listenable>[..._percentControllers.values];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText('Деление по фондам', style: AppTypography.textH1),
        AppText(
          'Здесь ты можешь поделить операцию по фондам на своё усмотрение. '
          'Не забывай, что сумма процентов всегда должна равняться 100,00%!',
          overflow: TextOverflow.clip,
        ),
        const SizedBox(height: AppSpacing.s12),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s16,
              children: _existingFunds.map((fund) =>
                FundShareRow(
                  fundName: fund.name,
                  controller: _percentControllers[fund.uuid]!,
                ),
              ).toList(),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s32),
        ListenableBuilder(
          listenable: Listenable.merge(buttonListenables),
          builder: (_, _) {
            final sum = buttonListenables.fold<int>(
              0,
              (acc, c) => acc + ((c as AppFormFieldController).text.toScaledInt() ?? 0),
            );

            return AppButton(
              'Сохранить',
              sum == FundConstants.maxPercent ? _onSave : null,
            );
          },
        ),
      ],
    );
  }
}
