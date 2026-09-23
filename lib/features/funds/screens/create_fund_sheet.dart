// lib/features/funds/screens/create_fund_sheet.dart
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateFundSheet extends ConsumerStatefulWidget {
  const CreateFundSheet({super.key});

  @override
  ConsumerState<CreateFundSheet> createState() => _CreateFundSheetState();
}

class _CreateFundSheetState extends ConsumerState<CreateFundSheet> {
  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(left: AppSpacing.s4, right: AppSpacing.s4, bottom: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s3,
          children: [
            Text('Создание фонда', style: AppTypography.textH1,),
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.s4),
              child: ElevatedButton(onPressed: () => _nextButtonOnPressed(), child: Text('Продолжить')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _nextButtonOnPressed() async {
    final fundRepo = ref.read(fundRepositoryProvider);
    final err = await fundRepo.create(name: 'Новый фонд', percent: 0);

    if (mounted && err == null) Navigator.of(context).pop();
  }
}