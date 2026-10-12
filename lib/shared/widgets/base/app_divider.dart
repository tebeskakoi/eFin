import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return Expanded(
      child: Divider(
        thickness: AppSizes.dividerHeight,
        color: colors.divider,
      ),
    );
  }
}
