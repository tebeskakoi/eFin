import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/glass_effect.dart';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadii.fullAll,
      child: BackdropFilter(
        filter: GlassEffect.blurFilter,
        child: Container(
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
