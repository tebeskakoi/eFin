import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const BottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.fullAll,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.transparent, // isActive ? colors.bgSelectedBottomMenu : Colors.transparent
          borderRadius: AppRadii.fullAll,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: colors.bgPrimary,
              size: 30,
            ),
            Text(label,
              style: AppTypography.micro.copyWith(color: colors.bgPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          ],
        ),
      ),
    );
  }
}