import 'dart:math';

import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/features/transactions/data/transaction_repository.dart';
import 'package:efin/shared/widgets/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateTransactionSheet extends ConsumerStatefulWidget {
  const CreateTransactionSheet({super.key});

  @override
  ConsumerState<CreateTransactionSheet> createState() => _CreateTransactionSheetState();
}

class _CreateTransactionSheetState extends ConsumerState<CreateTransactionSheet> {
  TransactionType _type = TransactionType.expense;

  Future<void> _onCreate() async {
    final repo = ref.read(transactionRepositoryProvider);
    final error = await repo.create(txType: _type);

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
            child:_buildViewIncomeAndExpense(),
          ),
        ),
      ),
    );
  }

  Widget _buildViewIncomeAndExpense() {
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
                    TransactionType.expense: "Расход",
                    TransactionType.income: "Доход",
                  },
                  activeSegment: _type,
                  onSelectionChanged: (value) => setState(() => _type = value),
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