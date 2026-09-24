import 'package:efin/core/theme/app_colors.dart';
import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/shared/widgets/glass_container.dart';
import 'package:flutter/material.dart';

class AppFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const AppFab({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return SizedBox(
      width: 64,
      height: 64,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.fullAll,
        child: GlassContainer(
          child: Icon(icon, size: 24, color: colors.bgPrimary,)
        )
      )
    );
  }
}