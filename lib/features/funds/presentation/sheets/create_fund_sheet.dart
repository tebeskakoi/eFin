import 'package:efin/core/result/result.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/core/formatters/percent_input_formatter.dart';
import 'package:efin/core/formatters/range_input_formatter.dart';
import 'package:efin/core/parsers/scaled_int_parser.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/funds/domain/fund_constants.dart';
import 'package:efin/shared/widgets/composite/app_form_field_controller.dart';
import 'package:efin/shared/widgets/base/app_button.dart';
import 'package:efin/shared/widgets/layout/sheet_layout.dart';
import 'package:efin/shared/widgets/composite/app_form_field.dart';
import 'package:efin/features/funds/presentation/widgets/fund_share_row.dart';
import 'package:efin/shared/widgets/layout/modal_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _CreateFundSheetStep { form, redistribution }

class CreateFundSheet extends ConsumerStatefulWidget {
  const CreateFundSheet({super.key, this.editingFund});

  final Fund? editingFund;

  @override
  ConsumerState<CreateFundSheet> createState() => _CreateFundSheetState();
}

class _CreateFundSheetState extends ConsumerState<CreateFundSheet> {
  final _nameController = AppFormFieldController();
  final _percentController = AppFormFieldController();
  final Map<String, AppFormFieldController> _fundInputs = {};

  _CreateFundSheetStep _step = _CreateFundSheetStep.form;
  int? _originalPercent;
  List<Fund> _existingFunds = [];

  bool get _isEditing => widget.editingFund != null;
  String get _name => _nameController.text.trim();
  int get _percent => _percentController.text.toScaledInt() ?? 0;

  @override
  void initState() {
    super.initState();
    final fund = widget.editingFund;
    if (fund != null) {
      _nameController.text = fund.name;
      _percentController.text = NumberFormatting.format(fund.distributionPercent);
      _originalPercent = fund.distributionPercent;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _percentController.dispose();
    _disposeFundInputs();
    super.dispose();
  }

  void _disposeFundInputs() {
    for (final input in _fundInputs.values) {
      input.dispose();
    }
    _fundInputs.clear();
  }

  String _continueButtonLabel() {
    if (_isEditing) {
      return _percent == _originalPercent ? 'Сохранить' : 'Продолжить';
    }
    return _percent == 0 ? 'Создать' : 'Продолжить';
  }

  Future<void> _onContinue() async {
    final repo = ref.read(fundRepositoryProvider);
    final name = _name;
    final percent = _percent;

    if (_isEditing ? _originalPercent != percent : percent != 0) {
      return _goToRedistributionStep(repo);
    }

    final result = _isEditing
        ? await repo.edit(widget.editingFund!.uuid, name: name)
        : await repo.create(name: name, percent: 0);

    if (!mounted) return;
    _handleResult(result);
  }

  Future<void> _goToRedistributionStep(FundRepository repo) async {
    final result = await repo.getAll();
    if (!mounted) return;
    if (result.isFailure) return debugPrint(result.errorOrNull.toString());

    final editingUuid = widget.editingFund?.uuid;
    final funds = result.valueOrNull!..sort((a, b) {
      if (editingUuid != null) {
        final aIsEdited = a.uuid == editingUuid;
        final bIsEdited = b.uuid == editingUuid;
        if (aIsEdited != bIsEdited) return aIsEdited ? -1 : 1;
      }
      return b.distributionPercent.compareTo(a.distributionPercent);
    });

    _disposeFundInputs();
    _existingFunds = funds;
    for (final fund in funds) {
      _fundInputs[fund.uuid] = AppFormFieldController()
          ..text = widget.editingFund != null
              && fund.uuid == widget.editingFund!.uuid
                  ? NumberFormatting.format(_percent)
                  : NumberFormatting.format(fund.distributionPercent);
    }

    FocusScope.of(context).unfocus();
    setState(() => _step = _CreateFundSheetStep.redistribution);
  }

  Future<void> _onConfirmRedistribution() async {
    final name = _name;
    final percent = _percent;

    final updates = <String, int>{};
    for (final fund in _existingFunds) {
      final uuid = fund.uuid;
      updates[uuid] = _fundInputs[uuid]?.text.toScaledInt() ?? 0;
    }

    final repo = ref.read(fundRepositoryProvider);

    final result = _isEditing
        ? await repo.edit(
          widget.editingFund!.uuid,
          name: name,
          allFundPercents: updates
        )
        : await repo.create(
          name: name,
          percent: percent,
          allFundPercents: updates
        );

    if (!mounted) return;
    _handleResult(result);
  }

  void _handleResult(Result result) {
    final error = result.errorOrNull;
    if (error == null) return Navigator.of(context).pop();
    debugPrint(error.toString());
  }

  @override
  Widget build(BuildContext context) =>
      ModalFormSheet(child: _step == _CreateFundSheetStep.form
          ? _buildFormStep()
          : _buildRedistributionStep());

  Widget _buildFormStep() {
    return SheetLayout(
      key: const ValueKey('form_step'),
      title: _isEditing ? 'Редактирование фонда' : 'Создание фонда',
      action: ListenableBuilder(
        listenable: Listenable.merge([_nameController, _percentController]),
        builder: (context, _) {
          return AppButton(_continueButtonLabel(), _name.isNotEmpty
              ? _onContinue
              : null);
        },
      ),
      children: [
        AppFormField(
          label: 'Название',
          controller: _nameController,
          hintText: 'Введите текст',
          maxLength: FundConstants.maxNameLength,
        ),
        AppFormField(
          controller: _percentController,
          label: 'Доля',
          description: 'Именно тут решается какая часть дохода будет '
              'отчисляться на этот фонд. Если указать 0, то фонд будет целевым',
          hintText: '0,00',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixText: '%',
          inputFormatters: [
            PercentInputFormatter(),
            RangeInputFormatter(max: 100),
          ],
          lostFocusFormatter: (s) => NumberFormatting.format(s.toScaledInt() ?? 0),
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }

  Widget _buildRedistributionStep() {
    final buttonListenables = <Listenable>[
      if (!_isEditing) _percentController,
      ..._existingFunds.map((f) => _fundInputs[f.uuid]!),
    ];

    return SheetLayout(
      key: const ValueKey('redistribution_step'),
      title: 'Редактирование долей',
      description: 'Сумма долей всех фондов всегда должна равняться 100,00%',
      action: ListenableBuilder(
        listenable: Listenable.merge(buttonListenables),
        builder: (_, _) {
          final sum = buttonListenables.fold<int>(
            0,
            (acc, c) => acc + ((c as AppFormFieldController).text.toScaledInt() ?? 0),
          );

          return AppButton(
            _isEditing ? 'Сохранить' : 'Создать фонд',
            sum == FundConstants.maxPercent ? _onConfirmRedistribution : null,
          );
        },
      ),
      children: [
        if (!_isEditing)
          FundShareRow(
            fundName: _nameController.text.trim(),
            controller: _percentController,
            isHighlighted: true,
          ),

        ..._existingFunds.map((fund) {
          final input = _fundInputs[fund.uuid]!;
          return FundShareRow(
            fundName: fund.name,
            controller: input,
            isHighlighted: widget.editingFund != null
                ? widget.editingFund!.uuid == fund.uuid
                : false,
          );
        }),
      ],
    );
  }
}
