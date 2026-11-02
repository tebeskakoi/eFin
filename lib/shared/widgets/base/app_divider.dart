import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: AppSizes.dividerHeight,
      thickness: AppSizes.dividerHeight,
      color: context.colors.divider,
    );
  }
}
