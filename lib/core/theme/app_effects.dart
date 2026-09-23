import 'dart:ui';
import 'package:efin/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppEffects {

  // ОБЫЧНОЕ РАЗМЫТИЕ ФОНА

  static const double blurRadius = 5;

  static ImageFilter get blurFilter => ImageFilter.blur(
    sigmaX: blurRadius,
    sigmaY: blurRadius,
    tileMode: TileMode.clamp,
  );

  // СТЕКЛО (GLASS)

  /// Градиент для имитации света.
  /// Источник света под углом -45° → из верхнего-левого угла.
  static LinearGradient get glassLightGradient {
    final base = AppColors.bgEffect;

    return LinearGradient(
      begin: Alignment.topLeft,       // соответствует углу -45°
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(Colors.white.withValues(alpha: 0.10), base),
        base,
        Color.alphaBlend(Colors.black.withValues(alpha: 0.10), base),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// Тонкая светлая рамка по краю — имитирует глубину стекла.
  static Border get glassBorder => Border.all(
    color: Colors.white.withValues(alpha: 0.15),
    width: 0.5,
  );

}