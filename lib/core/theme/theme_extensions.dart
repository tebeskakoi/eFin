import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppCustomColors extends ThemeExtension<AppCustomColors> {
  final Color primary;
  final Color negative;
  final Color positive;
  final Color textPrimary;
  final Color textSecondary;
  final Color surfaceAction;
  final Color surfaceDefault;
  final Color background;
  final Color tabActive;
  final Color scrim;
  final Color iconOnDark;

  const AppCustomColors({
    required this.primary,
    required this.negative,
    required this.positive,
    required this.textPrimary,
    required this.textSecondary,
    required this.surfaceAction,
    required this.surfaceDefault,
    required this.background,
    required this.tabActive,
    required this.scrim,
    required this.iconOnDark,
  });

  static const light = AppCustomColors(
    primary: AppColors.primary,
    negative: AppColors.negative,
    positive: AppColors.positive,
    textPrimary: AppColors.black,
    textSecondary: AppColors.nerolacRockslide,
    surfaceAction: AppColors.antiflashWhite,
    surfaceDefault: AppColors.ghostWhite,
    background: AppColors.white,
    tabActive: AppColors.white30,
    scrim: AppColors.black50,
    iconOnDark: AppColors.white,
  );

  @override
  AppCustomColors copyWith({
    Color? primary,
    Color? negative,
    Color? positive,
    Color? textPrimary,
    Color? textSecondary,
    Color? surfaceAction,
    Color? surfaceDefault,
    Color? background,
    Color? tabActive,
    Color? scrim,
    Color? iconOnDark,
  }) {
    return AppCustomColors(
      primary: primary ?? this.primary,
      negative: negative ?? this.negative,
      positive: positive ?? this.positive,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      surfaceAction: surfaceAction ?? this.surfaceAction,
      surfaceDefault: surfaceDefault ?? this.surfaceDefault,
      background: background ?? this.background,
      tabActive: tabActive ?? this.tabActive,
      scrim: scrim ?? this.scrim,
      iconOnDark: iconOnDark ?? this.iconOnDark,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      primary: Color.lerp(primary, other.primary, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      surfaceAction: Color.lerp(surfaceAction, other.surfaceAction, t)!,
      surfaceDefault: Color.lerp(surfaceDefault, other.surfaceDefault, t)!,
      background: Color.lerp(background, other.background, t)!,
      tabActive: Color.lerp(tabActive, other.tabActive, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      iconOnDark: Color.lerp(iconOnDark, other.iconOnDark, t)!,
    );
  }
}
