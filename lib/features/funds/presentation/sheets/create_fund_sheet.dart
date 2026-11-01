import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/formatters/percent_input_formatter.dart';
import 'package:fintuck/core/formatters/range_input_formatter.dart';
import 'package:fintuck/core/parsers/scaled_int_parser.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/funds/data/funds_list_provider.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/funds/presentation/widgets/fund_share_row.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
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
      _percentController.text = NumberFormatting.format(
        fund.distributionPercent,
      );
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

  String _continueButtonLabel(AppLocalizations l10n) {
    if (_isEditing) {
      return _percent == _originalPercent
          ? l10n.fundFormSaveButton
          : l10n.fundFormNextButton;
    }
    return _percent == 0 ? l10n.fundFormCreateButton : l10n.fundFormNextButton;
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
    final result = ref.read(fundsListProvider).value;
    if (!mounted || result == null) return;
    if (result.isFailure) return debugPrint(result.errorOrNull.toString());

    final editingUuid = widget.editingFund?.uuid;
    final funds = result.valueOrNull!
      ..sort((a, b) {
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
        ..text =
            widget.editingFund != null && fund.uuid == widget.editingFund!.uuid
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
            allFundPercents: updates,
          )
        : await repo.create(
            name: name,
            percent: percent,
            allFundPercents: updates,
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
  Widget build(BuildContext context) {
    return ModalFormSheet(
      child: _step == _CreateFundSheetStep.form
          ? _buildFormStep()
          : _buildRedistributionStep(),
    );
  }

  Widget _buildFormStep() {
    final l10n = context.l10n;

    return SheetLayout(
      key: const ValueKey('form_step'),
      title: _isEditing ? l10n.fundFormEditTitle : l10n.fundFormCreateTitle,
      action: ListenableBuilder(
        listenable: Listenable.merge([_nameController, _percentController]),
        builder: (context, _) {
          return AppButton(
            _continueButtonLabel(l10n),
            _name.isNotEmpty ? _onContinue : null,
          );
        },
      ),
      children: [
        AppFormField(
          label: l10n.fundFormNameLabel,
          controller: _nameController,
          hintText: l10n.fundFormNameHint,
          maxLength: FundConstants.maxNameLength,
        ),
        AppFormField(
          controller: _percentController,
          label: l10n.fundFormPercentLabel,
          description: l10n.fundFormPercentDescription,
          hintText: l10n.fundFormPercentHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixText: l10n.fundFormPercentSuffix,
          inputFormatters: [
            PercentInputFormatter(),
            RangeInputFormatter(max: 100),
          ],
          lostFocusFormatter: (s) =>
              NumberFormatting.format(s.toScaledInt() ?? 0),
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }

  Widget _buildRedistributionStep() {
    final l10n = context.l10n;

    final buttonListenables = <Listenable>[
      if (!_isEditing) _percentController,
      ..._existingFunds.map((f) => _fundInputs[f.uuid]!),
    ];

    return SheetLayout(
      key: const ValueKey('redistribution_step'),
      title: l10n.fundRedistributionTitle,
      description: l10n.fundRedistributionDescription,
      action: ListenableBuilder(
        listenable: Listenable.merge(buttonListenables),
        builder: (_, _) {
          final sum = buttonListenables.fold<int>(
            0,
            (acc, c) =>
                acc + ((c as AppFormFieldController).text.toScaledInt() ?? 0),
          );

          return AppButton(
            _isEditing
                ? l10n.fundRedistributionSaveButton
                : l10n.fundRedistributionCreateButton,
            sum == FundConstants.maxPercent ? _onConfirmRedistribution : null,
          );
        },
      ),
      children: [
        Column(
          spacing: AppSpacing.s8,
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
        ),
      ],
    );
  }
}
