import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/core/utils/formatters/percent_input_formatter.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/utils/parsers/string_to_scaled_int.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/shared/widgets/controls/app_form_field.dart';
import 'package:efin/features/funds/widgets/fund_share_row.dart';
import 'package:efin/shared/widgets/base/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateFundSheet extends ConsumerStatefulWidget {
  final Fund? editingFund;

  const CreateFundSheet({super.key, this.editingFund});

  @override
  ConsumerState<CreateFundSheet> createState() => _CreateFundSheetState();
}

class _CreateFundSheetState extends ConsumerState<CreateFundSheet> {
  static const _maxPercent = 100 * 100;

  final _nameController = TextEditingController();
  final _percentController = TextEditingController();
  final _percentFocus = FocusNode();
  String? _nameError;
  String? _percentError;

  int _step = 0;
  int? _originalPercent;
  List<Fund> _existingFunds = [];
  final Map<String, _ExistingFundPercentInput> _existingFundInputs = {};

  bool get _isEditing => widget.editingFund != null;

  @override
  void initState() {
    super.initState();

    if (widget.editingFund != null) {
      _nameController.text = widget.editingFund!.name;
      _percentController.text = widget.editingFund!.distributionPercent.format(useGrouping: false);
      _originalPercent = widget.editingFund!.distributionPercent;
    }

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

    _disposeExistingFundInputs();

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

  void _disposeExistingFundInputs() {
    for (final input in _existingFundInputs.values) {
      input.dispose();
    }

    _existingFundInputs.clear();
  }

  void _formatAndSet(TextEditingController controller) {
    final parsed = _parsePercent(controller.text);
    if (parsed == null || parsed < 0 || parsed > 10000) return;
    final formatted = _formatPercent(parsed);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  int? _parsePercent(String text) {
    return text.toScaledInt(emptyValue: 0);
  }

  String _formatPercent(int value) => value.format(useGrouping: false);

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
      setState(
        () => _nameError =
            'Название фонда должно содержать не больше 50 символов',
      );
      return;
    }
    if (percent == null) {
      setState(
        () => _percentError =
            'Надо указать долю от 0,00% до 100,00% включительно',
      );
      return;
    }

    final repo = ref.read(fundRepositoryProvider);

    final Result? error;
    if (_isEditing && widget.editingFund!.distributionPercent == percent) {
      error = await repo.edit(
        widget.editingFund!.uuid,
        name: name
      );
    } else if (_isEditing) {
      await _goToStep1(repo);
      return;
    } else if (percent == 0) {
      error = await repo.create(
        name: name,
        percent: percent,
      );
    } else {
      await _goToStep1(repo);
      return;
    }

    if (!mounted) return;

    if (error.errorOrNull is EmptyFundName) {
      setState(() => _nameError = 'Тут надо ввести название фонда');
      return;
    }
    if (error.errorOrNull is FundNameTooLong) {
      setState(
        () => _nameError =
            'Название фонда должно содержать не больше 50 символов',
      );
      return;
    }
    if (error.errorOrNull is PercentageOutOfRange) {
      setState(
        () => _percentError =
            'Надо указать долю от 0,00% до 100,00% включительно',
      );
      return;
    }

    if (error.errorOrNull != null) {
      debugPrint(error.errorOrNull.toString());
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _goToStep1(FundRepository repo) async {
    final result = await repo.getAll();

    if (!mounted) return;

    if (result.isFailure) return;
    final existing = result.valueOrNull!;
    existing.sort(
      (b, a) => a.distributionPercent.compareTo(b.distributionPercent),
    );

    _disposeExistingFundInputs();

    _existingFunds = existing;
    for (final fund in existing) {
      _existingFundInputs[fund.uuid] = _ExistingFundPercentInput(
        initialValue: fund.distributionPercent,
        onChanged: _onPercentChanged,
      );
    }

    FocusScope.of(context).unfocus();
    setState(() => _step = 1);
  }

  Future<void> _onCreateWithRedistribution() async {
    final name = _nameController.text.trim();
    final percent = _parsePercent(_percentController.text);
    if (percent == null) return;

    final updates = <String, int>{};
    for (final fund in _existingFunds) {
      final input = _existingFundInputs[fund.uuid]!;
      final parsed = _parsePercent(input.controller.text);
      if (parsed == null) return;
      updates.addEntries(<String, int>{fund.uuid: parsed}.entries);
    }
    debugPrint(updates.toString());

    final repo = ref.read(fundRepositoryProvider);

    final Result? error;
    if (_isEditing) {
      error = await repo.edit(
        widget.editingFund!.uuid,
        name: name,
        allFundPercents: updates,
      );
    } else {
      error = await repo.create(
        name: name,
        percent: percent,
        allFundPercents: updates,
      );
    }

    if (!mounted) return;
    if (error.errorOrNull != null) {
      debugPrint(error.errorOrNull.toString());
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ModalFormSheet(child: _step == 0 ? _buildStep0() : _buildStep1());
  }

  Widget _buildStep0() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _isEditing ? 'Редактирование фонда' : 'Создание фонда',
          style: AppTypography.textH1
        ),
        const SizedBox(height: AppSpacing.s12),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.s4,
              children: [
                AppFormField(
                  label: 'Название',
                  controller: _nameController,
                  errorText: _nameError,
                  hintText: 'Введите текст',
                ),
                AppFormField(
                  label: 'Доля',
                  description:
                      'Именно тут решается какая часть дохода будет '
                      'отчисляться на этот фонд. Если указать 0, то фонд будет целевым',
                  hintText: '0,00',
                  controller: _percentController,
                  focusNode: _percentFocus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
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
          child: Text(_continueButtonLabel()),
        ),
      ],
    );
  }

  String _continueButtonLabel() {
    final text = _percentController.text.trim();
    if (text.isEmpty) return _isEditing ? 'Сохранить' : 'Создать';

    final parsed = _parsePercent(text);

    if (_isEditing) {
      return parsed == _originalPercent ? 'Сохранить' : 'Продолжить';
    }
    return parsed == 0 ? 'Создать' : 'Продолжить';
  }

  Widget _buildStep1() {
    int sum = _parsePercent(_percentController.text) ?? 0;
    for (final fund in _existingFunds) {
      final input = _existingFundInputs[fund.uuid]!;
      final parsed = _parsePercent(input.controller.text);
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
        const SizedBox(height: AppSpacing.s12),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              spacing: AppSpacing.s8,
              children: [
                FundShareRow(
                  fundName: _nameController.text.trim(),
                  controller: _percentController,
                  focusNode: _percentFocus,
                  isHighlighted: true,
                ),

                ..._existingFunds.map((fund) {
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
          onPressed: sumValid ? _onCreateWithRedistribution : null,
          child: Text(_isEditing ? 'Сохранить' : 'Создать фонд'),
        ),
      ],
    );
  }
}

class _ExistingFundPercentInput {
  _ExistingFundPercentInput({
    required int initialValue,
    required this.onChanged,
  }) : controller = TextEditingController(
         text: initialValue.format(useGrouping: false),
       ),
       focusNode = FocusNode() {
         controller.addListener(onChanged);
         focusNode.addListener(_formatOnFocusLoss);
       }

  final VoidCallback onChanged;
  final TextEditingController controller;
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
