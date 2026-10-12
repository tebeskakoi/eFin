import 'dart:ui';

import 'package:fintuck/core/theme/tokens/app_colors.dart';
import 'package:flutter/material.dart';

class GlassEffect {
  static const double blurRadius = 5;

  static final ImageFilter blurFilter = ImageFilter.blur(
    sigmaX: blurRadius,
    sigmaY: blurRadius,
    tileMode: TileMode.clamp,
  );

  static final LinearGradient glassLightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.alphaBlend(Colors.white.withValues(alpha: 0.10), AppColors.black50),
      AppColors.black50,
      Color.alphaBlend(Colors.black.withValues(alpha: 0.10), AppColors.black50),
    ],
    stops: const [0.0, 0.5, 1.0],
  );

  static final Border glassBorder = Border.all(
    color: Colors.white.withValues(alpha: 0.15),
    width: 0.5,
  );
}
