import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppDragHandle extends StatelessWidget {
  const AppDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.sheetDragHandleWidth,
      height: AppSizes.sheetDragHandleHeight,
      margin: const EdgeInsets.only(
        top: AppSpacing.s16,
        bottom: AppSpacing.s24,
      ),
      decoration: BoxDecoration(
        color: context.colors.sheetDragHandle,
        borderRadius: AppRadii.fullAll,
      ),
    );
  }
}
