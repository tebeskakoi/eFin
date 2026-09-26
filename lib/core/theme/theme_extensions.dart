import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppCustomColors extends ThemeExtension<AppCustomColors> {
  final Color primary;
  final Color secondary;
  final Color negative;
  final Color lightNegative;
  final Color positive;
  final Color lightPositive;
  final Color textPrimary;
  final Color textSecondary;
  final Color bgActions;
  final Color bgBlocks;
  final Color bgPrimary;
  final Color bgSelectedBottomMenu;
  final Color bgDarkTheme;
  final Color bgEffect;

  const AppCustomColors({
    required this.primary,
    required this.secondary,
    required this.negative,
    required this.lightNegative,
    required this.positive,
    required this.lightPositive,
    required this.textPrimary,
    required this.textSecondary,
    required this.bgActions,
    required this.bgBlocks,
    required this.bgPrimary,
    required this.bgSelectedBottomMenu,
    required this.bgDarkTheme,
    required this.bgEffect,
  });

  static const light = AppCustomColors(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    negative: AppColors.negative,
    lightNegative: AppColors.lightNegative,
    positive: AppColors.positive,
    lightPositive: AppColors.lightPositive,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    bgActions: AppColors.bgActions,
    bgBlocks: AppColors.bgBlocks,
    bgPrimary: AppColors.bgPrimary,
    bgSelectedBottomMenu: AppColors.bgSelectedBottomMenu,
    bgDarkTheme: AppColors.bgDarkTheme,
    bgEffect: AppColors.bgEffect,
  );

  @override
  AppCustomColors copyWith({
    Color? primary,
    Color? secondary,
    Color? negative,
    Color? lightNegative,
    Color? positive,
    Color? lightPositive,
    Color? textPrimary,
    Color? textSecondary,
    Color? bgActions,
    Color? bgBlocks,
    Color? bgPrimary,
    Color? bgSelectedBottomMenu,
    Color? bgDarkTheme,
    Color? bgEffect,
  }) {
    return AppCustomColors(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      negative: negative ?? this.negative,
      lightNegative: lightNegative ?? this.lightNegative,
      positive: positive ?? this.positive,
      lightPositive: lightPositive ?? this.lightPositive,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      bgActions: bgActions ?? this.bgActions,
      bgBlocks: bgBlocks ?? this.bgBlocks,
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSelectedBottomMenu: bgSelectedBottomMenu ?? this.bgSelectedBottomMenu,
      bgDarkTheme: bgDarkTheme ?? this.bgDarkTheme,
      bgEffect: bgEffect ?? this.bgEffect,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      lightNegative: Color.lerp(lightNegative, other.lightNegative, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      lightPositive: Color.lerp(lightPositive, other.lightPositive, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      bgActions: Color.lerp(bgActions, other.bgActions, t)!,
      bgBlocks: Color.lerp(bgBlocks, other.bgBlocks, t)!,
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSelectedBottomMenu: Color.lerp(
        bgSelectedBottomMenu,
        other.bgSelectedBottomMenu,
        t,
      )!,
      bgDarkTheme: Color.lerp(bgDarkTheme, other.bgDarkTheme, t)!,
      bgEffect: Color.lerp(bgEffect, other.bgEffect, t)!,
    );
  }
}
