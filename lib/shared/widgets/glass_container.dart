import 'dart:ui';
import '../../core/theme/app_radii.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_effects.dart';

/// Контейнер со стеклянным эффектом
/// Используется для нижнего меню и FAB
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppEffects.blurRadius,
          sigmaY: AppEffects.blurRadius,
          tileMode: TileMode.clamp,
        ),
        child: Container(
          height: 64,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.full),
            border: AppEffects.glassBorder,
            gradient: AppEffects.glassLightGradient,
          ),
          child: child,
        ),
      ),
    );
  }
}