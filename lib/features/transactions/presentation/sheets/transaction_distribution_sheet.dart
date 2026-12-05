import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/parsers/scaled_int_parser.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/funds/presentation/widgets/fund_share_row.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/composite/app_form_field_controller.dart';
import 'package:fintuck/shared/widgets/layout/modal_form_sheet.dart';
import 'package:fintuck/shared/widgets/layout/sheet_layout.dart';
import 'package:flutter/material.dart';

class TransactionDistributionSheet extends StatefulWidget {
  const TransactionDistributionSheet({
    super.key,
    required this.funds,
    this.initialDistribution = const {},
  });

  final List<EnrichedFund> funds;
  final Map<String, int> initialDistribution;

  @override
  State<TransactionDistributionSheet> createState() =>
      _TransactionDistributionSheetState();
}

class _TransactionDistributionSheetState
    extends State<TransactionDistributionSheet> {
  final _percentControllers = <String, AppFormFieldController>{};

  @override
  void initState() {
    super.initState();
    for (final fund in widget.funds) {
      final controller = AppFormFieldController();
      final initial = widget.initialDistribution[fund.uuid];
      final percent = initial ?? fund.distributionPercent;
      controller.text = NumberFormatting.format(percent, useGrouping: false);
      _percentControllers[fund.uuid] = controller;
    }
  }

  @override
  void dispose() {
    for (final c in _percentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSave() {
    final result = <String, int>{};
    for (final fund in widget.funds) {
      final parsed = _percentControllers[fund.uuid]?.text.toScaledInt() ?? 0;
      if (parsed == 0) continue;
      result[fund.uuid] = parsed;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final listenables = _percentControllers.values.toList();

    return ModalFormSheet(
      child: SheetLayout(
        title: l10n.transactionDistributeTitle,
        description: l10n.transactionDistributeDescription,
        action: ListenableBuilder(
          listenable: Listenable.merge(listenables),
          builder: (_, _) {
            final sum = listenables.fold<int>(
              0,
              (acc, c) => acc + (c.text.toScaledInt() ?? 0),
            );
            return AppButton(
              l10n.transactionDistributeSaveButton,
              sum == FundConstants.maxPercent ? _onSave : null,
            );
          },
        ),
        children: [
          Column(
            spacing: AppSpacing.s8,
            children: widget.funds
                .map(
                  (fund) => FundShareRow(
                    fundName: fund.name,
                    controller: _percentControllers[fund.uuid]!,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
