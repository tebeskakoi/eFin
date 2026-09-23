// lib/features/funds/screens/create_fund_sheet.dart
import 'dart:math';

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
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;
    final bottomInset = max(0.0, MediaQuery.of(context).viewInsets.bottom - AppSpacing.s4);

    return ConstrainedBox(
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
                  children: [
                    AppInput(label: 'Название', hintText: 'Введите текст', controller: _nameController, errorText: _nameError,)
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
    );
  }

  Future<void> _nextButtonOnPressed() async {
    final fundRepo = ref.read(fundRepositoryProvider);
    final name = _nameController.text;

    if (!mounted) return;
    final err = await fundRepo.create(name: name, percent: 0);
    if (err == FundError.emptyName) {
      setState(() {
        _nameError = 'Введите название фонда';
      });
    } else if (err == FundError.nameTooLong) {
      setState(() {
        _nameError = 'Название должно содержать до 50 символов';
      });
    }

    if (err == null) Navigator.of(context).pop();
  }
}