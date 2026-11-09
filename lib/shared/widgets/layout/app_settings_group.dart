import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/shared/widgets/base/app_divider.dart';
import 'package:flutter/material.dart';

class AppSettingsGroup extends StatelessWidget {
  const AppSettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceDefault,
        borderRadius: AppRadii.mdAll,
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) 
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                child: AppDivider(),
              ),
          ],
        ],
      ),
    );
  }
}
