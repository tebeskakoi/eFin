import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/shared/widgets/layout/glass_container.dart';
import 'package:flutter/material.dart';

class AppFab extends StatelessWidget {
  const AppFab({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: AppSizes.appFabSize,
        height: AppSizes.appFabSize,
        child: GlassContainer(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadii.fullAll,
              child: Icon(icon, color: colors.background),
            ),
          ),
        ),
      ),
    );
  }
}
