import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/local/models/category.dart';
import 'package:efin/shared/widgets/app_input.dart';
import 'package:flutter/material.dart';

class CategoriesChoice extends StatefulWidget {
  final TextEditingController controller;
  final List<Category> latestCategories;

  const CategoriesChoice({
    super.key,
    required this.controller,
    this.latestCategories = const [],
  });

  @override
  State<CategoriesChoice> createState() => _CategoriesChoiceState();
}

class _CategoriesChoiceState extends State<CategoriesChoice> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInput(
          label: 'Категория',
          hintText: 'Введите текст',
          controller: widget.controller,
          maxLines: 1,
          maxLength: 50,
        ),
        if (widget.latestCategories.isNotEmpty)
          const SizedBox(height: AppSpacing.s12),
        if (widget.latestCategories.isNotEmpty)
          Wrap(
            spacing: AppSpacing.s4,
            runSpacing: AppSpacing.s4,
            children: [
              for (final category in widget.latestCategories)
                ChoiceChip(
                  label: Text(category.name),
                  selected: false,
                  onSelected: (_) => setState(() => widget.controller.text = category.name),
                )
            ],
          ),
      ],
    );
  }
}
