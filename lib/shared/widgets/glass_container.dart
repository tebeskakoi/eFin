import 'package:efin/core/theme/app_radii.dart';
import 'package:efin/core/theme/glass_effect.dart';
import 'package:flutter/material.dart';

/// A pill-shaped container with a glass effect for persistent controls.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const GlassContainer({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadii.fullAll,
      child: BackdropFilter(
        filter: GlassEffect.blurFilter,
        child: Container(
          height: 64,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: AppRadii.fullAll,
            border: GlassEffect.glassBorder,
            gradient: GlassEffect.glassLightGradient,
          ),
          child: child,
        ),
      ),
    );
  }
}
