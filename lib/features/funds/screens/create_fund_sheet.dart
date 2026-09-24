import 'dart:math';

import 'package:efin/core/formatters/percent_input_formatter.dart';
import 'package:efin/core/result.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:efin/shared/widgets/fund_edit_percent_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateFundSheet extends ConsumerStatefulWidget {
  const CreateFundSheet({super.key});

  @override
  ConsumerState<CreateFundSheet> createState() => _CreateFundSheetState();
}

class _CreateFundSheetState extends ConsumerState<CreateFundSheet> {
  static const _maxPercent = 10000; // 100% в сотых долях

  final _nameController = TextEditingController();
  final _percentController = TextEditingController();
  final _percentFocus = FocusNode();
  String? _nameError;
  String? _percentError;

  // Шаг 1 — редактирование существующих
  int _step = 0;
  List<Fund> _existingFunds = [];
  final Map<String, TextEditingController> _percentControllers = {};
  final Map<String, FocusNode> _percentFocusNodes = {};

  @override
  void initState() {
    super.initState();
    _percentController.addListener(_onPercentChanged);
    _percentFocus.addListener(_onPercentFocusChanged);

  }

  @override
  void dispose() {
    _nameController.dispose();

    _percentController.removeListener(_onPercentChanged);
    _percentController.dispose();
    _percentFocus.removeListener(_onPercentFocusChanged);
    _percentFocus.dispose();
    
    _disposePercentControls();

    super.dispose();
  }

  void _onPercentChanged() {
    if (mounted) setState(() {});
  }

  void _onPercentFocusChanged() {
    if (!_percentFocus.hasFocus) {
      _formatAndSet(_percentController);
    }
  }

  void _disposePercentControls() {
    for (final c in _percentControllers.values) {
      c.dispose();
    }

    for (final f in _percentFocusNodes.values) {
      f.dispose();
    }

    _percentControllers.clear();
    _percentFocusNodes.clear();
  }

  void _formatAndSet(TextEditingController controller) {
    final parsed = _parsePercent(controller.text);
    if (parsed == null) return; // невалидное — не трогаем
    final formatted = _formatPercent(parsed);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  int? _parsePercent(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    final normalized = trimmed.replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null || value < 0 || value > 100) return null;
    return (value * 100).round();
  }

  String _formatPercent(int value) {
    final integer = value ~/ 100;
    final decimals = value % 100;
    return '$integer,${decimals.toString().padLeft(2, '0')}';
  }

  Future<void> _onContinue() async {
    setState(() {
      _nameError = null;
      _percentError = null;
    });

    final name = _nameController.text.trim();
    final percent = _parsePercent(_percentController.text);

    if (name.isEmpty) {
      setState(() => _nameError = 'Тут надо ввести название фонда');
      return;
    }
    if (name.length > 50) {
      setState(() => _nameError = 'Название фонда должно содержать не больше 50 символов');
      return;
    }
    if (percent == null) {
      setState(() => _percentError = 'Надо указать долю от 0,00% до 100,00% включительно');
      return;
    }

    final repo = ref.read(fundRepositoryProvider);
    final error = await repo.create(name: name, percent: percent);

    if (!mounted) return;

    if (error == FundError.overallPercentNot100) {
      await _goToStep1(repo);
      return;
    }

    if (error == FundError.emptyName) {
      setState(() => _nameError = 'Тут надо ввести название фонда');
      return;
    }
    if (error == FundError.nameTooLong) {
      setState(() => _nameError = 'Название фонда должно содержать не больше 50 символов');
      return;
    }
    if (error == FundError.percentOutOfRange) {
      setState(() => _percentError = 'Надо указать долю от 0,00% до 100,00% включительно');
      return;
    }

    if (error != null) return;

    Navigator.of(context).pop();
  }

  Future<void> _goToStep1(FundRepository repo) async {
    final result = await repo.get();
    
    if (!mounted) return;

    final List<Fund> existing;
    switch (result) {
      case Success(value: final funds):
        existing = funds;
      case Failure():
        return;
    }
    existing.sort((b, a) => a.distributionPercent.compareTo(b.distributionPercent));

    _disposePercentControls();

    _existingFunds = existing;
    for (final fund in existing) {
      _percentControllers[fund.uuid] = TextEditingController(
        text: _formatPercent(fund.distributionPercent),
      )..addListener(_onPercentChanged);

      final focus = FocusNode();
      focus.addListener(() {
        if (!focus.hasFocus) _formatAndSet(_percentControllers[fund.uuid]!);
      });

      _percentFocusNodes[fund.uuid] = focus;
    }

    FocusScope.of(context).unfocus();
    setState(() => _step = 1);
  }

  Future<void> _onCreateWithRedistribution() async {
    final name = _nameController.text.trim();
    final percent = _parsePercent(_percentController.text);
    if (percent == null) return;

    // Собираем обновления
    final updates = <FundPercentUpdate>[];
    for (final fund in _existingFunds) {
      final parsed = _parsePercent(_percentControllers[fund.uuid]!.text);
      if (parsed == null) return;
      updates.add(FundPercentUpdate(uuid: fund.uuid, percent: parsed));
    }

    final repo = ref.read(fundRepositoryProvider);
    final error = await repo.create(
      name: name,
      percent: percent,
      updates: updates,
    );

    if (!mounted) return;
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
            child: _step == 0 ? _buildStep0() : _buildStep1(),
          ),
        ),
      ),
    );
  }

  Widget _buildStep0() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Создание фонда', style: AppTypography.textH1),
        const SizedBox(height: AppSpacing.s3),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.s4,
              children: [
                AppInput(
                  label: 'Название',
                  controller: _nameController,
                  errorText: _nameError,
                  hintText: 'Введите текст',
                ),
                AppInput(
                  label: 'Доля',
                  description: 'Именно тут решается какая часть дохода будет '
                      'отчисляться на этот фонд. Если указать 0, то фонд будет целевым',
                  hintText: '0,00',
                  controller: _percentController,
                  focusNode: _percentFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  suffixText: '%',
                  inputFormatters: [PercentInputFormatter()],
                  errorText: _percentError,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        ElevatedButton(
          onPressed: _onContinue,
          child: _percentController.text.trim().isEmpty || _parsePercent(_percentController.text) == 0 ? Text('Создать') : Text('Продолжить'),
        ),
      ],
    );
  }

  Widget _buildStep1() {
    int sum = _parsePercent(_percentController.text) ?? 0;
    for (final fund in _existingFunds) {
      final parsed = _parsePercent(_percentControllers[fund.uuid]!.text);
      if (parsed != null) sum += parsed;
    }
    final sumValid = sum == _maxPercent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Редактирование долей', style: AppTypography.textH1),
        Text(
          'Сумма долей всех фондов всегда должна равняться 100,00%',
          style: AppTypography.textBody,
        ),
        const SizedBox(height: AppSpacing.s3),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.s2,
              children: [
                FundEditPercentCard(
                  fundName: _nameController.text.trim(),
                  controller: _percentController,
                  focusNode: _percentFocus,
                  isHighlighted: true,
                ),

                ..._existingFunds.map((fund) => FundEditPercentCard(
                  fundName: fund.name,
                  controller: _percentControllers[fund.uuid]!,
                  focusNode: _percentFocusNodes[fund.uuid]!,
                )),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.s4),

        ElevatedButton(
          onPressed: sumValid ? _onCreateWithRedistribution : null,
          child: const Text('Создать фонд'),
        ),
      ],
    );
  }
}