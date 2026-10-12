import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/shared/widgets/base/app_chip.dart';
import 'package:flutter/material.dart';

class AppChipWrap extends StatelessWidget {
  const AppChipWrap({
    super.key,
    required this.chipNames,
    required this.onSelected,
    this.selectedName,
  });

  final List<String> chipNames;
  final String? selectedName;
  final void Function(String? name) onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s4,
      runSpacing: AppSpacing.s4,
      children: chipNames
          .map(
            (n) => AppChip(
              n,
              selected: selectedName == n,
              onSelected: (selected) {
                onSelected(selected ? n : null);
              },
            ),
          )
          .toList(),
    );
  }
}
