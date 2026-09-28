import 'package:efin/shared/widgets/app_input.dart';
import 'package:flutter/material.dart';

class CategoriesChoice extends StatelessWidget {
  final TextEditingController controller;

  const CategoriesChoice({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInput(
          label: 'Категория',
          hintText: 'Введите текст',
          controller: controller,
          maxLines: 1,
          maxLength: 50,
        )
      ],
    );
  }
}
