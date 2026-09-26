import 'dart:ui';

import 'package:efin/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppEffects {
  static const double blurRadius = 5;

  static ImageFilter get blurFilter => ImageFilter.blur(
    sigmaX: blurRadius,
    sigmaY: blurRadius,
    tileMode: TileMode.clamp,
  );

  /// Gradient that simulates a light source from the top-left corner.
  static LinearGradient get glassLightGradient {
    final base = AppColors.bgEffect;

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(Colors.white.withValues(alpha: 0.10), base),
        base,
        Color.alphaBlend(Colors.black.withValues(alpha: 0.10), base),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// A thin highlight around the edge that gives the glass depth.
  static Border get glassBorder =>
      Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.5);
}
