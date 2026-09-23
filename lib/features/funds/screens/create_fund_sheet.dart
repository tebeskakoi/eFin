// lib/features/funds/screens/create_fund_sheet.dart
import 'dart:math';

import 'package:efin/core/formatters/percent_input_formatter.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateFundSheet extends ConsumerStatefulWidget {
  const CreateFundSheet({super.key});

  @override
  ConsumerState<CreateFundSheet> createState() => _CreateFundSheetState();
}

class _CreateFundSheetState extends ConsumerState<CreateFundSheet> {
  final _nameController = TextEditingController();
  final _percentController = TextEditingController();
  String? _nameError;
  String? _percentError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;
    final bottomInset = max(0.0, MediaQuery.of(context).viewInsets.bottom - AppSpacing.s4);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.only(left: AppSpacing.s4, right: AppSpacing.s4, bottom: AppSpacing.s8),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s3,
              children: [
                Text('Создание фонда', style: AppTypography.textH1,),
                SingleChildScrollView(
                  child: Column(
                    spacing: AppSpacing.s4,
                    children: [
                      AppInput(label: 'Название', hintText: 'Введите текст', controller: _nameController, errorText: _nameError,),
                      AppInput(
                        label: 'Доля',
                        description: 'Именно тут решается какая часть дохода будет отчисляться на этот фонд. Если указать 0, то фонд будет целевым',
                        hintText: 'Введите число',
                        controller: _percentController,
                        errorText: _percentError,
                        suffixText: '%',
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          PercentInputFormatter(),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s4),
                  child: ElevatedButton(onPressed: () => _nextButtonOnPressed(), child: Text('Продолжить')),
                ),
              ],
            ),
          ),
        ),
      )
    );
  }

  Future<void> _nextButtonOnPressed() async {
    final fundRepo = ref.read(fundRepositoryProvider);
    final name = _nameController.text;
    final percentText = _percentController.text.replaceAll(',', '.');
    final percent = double.parse(percentText) * 100;

    if (!mounted) return;
    final err = await fundRepo.create(name: name, percent: percent.toInt());
    if (err == FundError.emptyName) {
      setState(() {
        _nameError = 'Введите название фонда';
      });
    } else if (err == FundError.nameTooLong) {
      setState(() {
        _nameError = 'Название должно содержать до 50 символов';
      });
    } else if (err == FundError.percentOutOfRange) {
      setState(() {
        _percentError = 'Количество процентов должно быть от 0 до 100 включительно';
      });
    }

    if (err == null) Navigator.of(context).pop();
  }
}