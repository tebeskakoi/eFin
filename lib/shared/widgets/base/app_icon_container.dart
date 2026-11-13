import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppIconContainerSize {
  small(
    iconSize: AppSizes.xsIconSize,
    padding: AppSpacing.s4,
    borderRadius: AppRadii.smAll,
  ),
  medium(iconSize: AppSizes.sIconSize),
  large(iconSize: AppSizes.mIconSize);

  const AppIconContainerSize({
    required this.iconSize,
    this.padding = AppSpacing.s8,
    this.borderRadius = AppRadii.smdAll,
  });

  final double iconSize;
  final double padding;
  final BorderRadius borderRadius;
}

class AppIconContainer extends StatelessWidget {
  const AppIconContainer({
    super.key,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.size = AppIconContainerSize.medium,
  });

  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final AppIconContainerSize size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colors.surfaceDefault,
        borderRadius: size.borderRadius,
      ),
      padding: EdgeInsets.all(size.padding),
      child: Icon(
        icon,
        color: iconColor,
        size: size.iconSize,
      ),
    );
  }
}
