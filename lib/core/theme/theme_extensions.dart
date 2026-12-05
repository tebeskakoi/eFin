import 'package:flutter/material.dart';

import 'tokens/app_colors.dart';

class AppCustomColors extends ThemeExtension<AppCustomColors> {
  final Color primary;
  final Color negative;
  final Color positive;
  final Color positiveLight;
  final Color onPrimary;
  final Color onNegative;
  final Color textPrimary;
  final Color textSecondary;
  final Color textInverse;
  final Color surfaceAction;
  final Color surfaceDefault;
  final Color surfaceAuthButton;
  final Color background;
  final Color backgroundInverse;
  final Color tabActive;
  final Color scrim;
  final Color overlayBlack50;
  final Color divider;
  final Color sheetDragHandle;
  final Color onBottomNav;

  const AppCustomColors({
    required this.primary,
    required this.negative,
    required this.positive,
    required this.positiveLight,
    required this.onPrimary,
    required this.onNegative,
    required this.textPrimary,
    required this.textSecondary,
    required this.textInverse,
    required this.surfaceAction,
    required this.surfaceDefault,
    required this.surfaceAuthButton,
    required this.background,
    required this.backgroundInverse,
    required this.tabActive,
    required this.scrim,
    required this.overlayBlack50,
    required this.divider,
    required this.sheetDragHandle,
    required this.onBottomNav,
  });

  static const light = AppCustomColors(
    primary: AppColors.primary,
    negative: AppColors.negative,
    positive: AppColors.positive,
    positiveLight: AppColors.positiveLight,
    onPrimary: AppColors.black,
    onNegative: AppColors.white,
    textPrimary: AppColors.black,
    textSecondary: AppColors.nerolacRockslide,
    textInverse: AppColors.gallery,
    surfaceAction: AppColors.antiflashWhite,
    surfaceDefault: AppColors.ghostWhite,
    surfaceAuthButton: AppColors.black,
    background: AppColors.white,
    backgroundInverse: AppColors.codGray,
    tabActive: AppColors.white30,
    scrim: AppColors.black50,
    overlayBlack50: AppColors.black50,
    divider: AppColors.gainsborough,
    sheetDragHandle: AppColors.black,
    onBottomNav: AppColors.white,
  );

  static const dark = AppCustomColors(
    primary: AppColors.primary,
    negative: AppColors.darkNegative,
    positive: AppColors.darkPositive,
    positiveLight: AppColors.darkPositiveLight,
    onPrimary: AppColors.black,
    onNegative: AppColors.white,
    textPrimary: AppColors.gallery,
    textSecondary: AppColors.quickSilver,
    textInverse: AppColors.black,
    surfaceAction: AppColors.bastille,
    surfaceDefault: AppColors.eerieBlack,
    surfaceAuthButton: AppColors.white,
    background: AppColors.codGray,
    backgroundInverse: AppColors.white,
    tabActive: AppColors.white10,
    scrim: AppColors.black70,
    overlayBlack50: AppColors.black70,
    divider: AppColors.charade,
    sheetDragHandle: AppColors.tundora,
    onBottomNav: AppColors.white,
  );

  @override
  AppCustomColors copyWith({
    Color? primary,
    Color? negative,
    Color? positive,
    Color? positiveLight,
    Color? onPrimary,
    Color? onNegative,
    Color? textPrimary,
    Color? textSecondary,
    Color? textInverse,
    Color? surfaceAction,
    Color? surfaceDefault,
    Color? surfaceAuthButton,
    Color? background,
    Color? backgroundInverse,
    Color? tabActive,
    Color? scrim,
    Color? overlayBlack50,
    Color? divider,
    Color? sheetDragHandle,
    Color? onBottomNav,
  }) {
    return AppCustomColors(
      primary: primary ?? this.primary,
      negative: negative ?? this.negative,
      positive: positive ?? this.positive,
      positiveLight: positiveLight ?? this.positiveLight,
      onPrimary: onPrimary ?? this.onPrimary,
      onNegative: onNegative ?? this.onNegative,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textInverse: textInverse ?? this.textInverse,
      surfaceAction: surfaceAction ?? this.surfaceAction,
      surfaceDefault: surfaceDefault ?? this.surfaceDefault,
      surfaceAuthButton: surfaceAuthButton ?? this.surfaceAuthButton,
      background: background ?? this.background,
      backgroundInverse: backgroundInverse ?? this.backgroundInverse,
      tabActive: tabActive ?? this.tabActive,
      scrim: scrim ?? this.scrim,
      overlayBlack50: overlayBlack50 ?? this.overlayBlack50,
      divider: divider ?? this.divider,
      sheetDragHandle: sheetDragHandle ?? this.sheetDragHandle,
      onBottomNav: onBottomNav ?? this.onBottomNav,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      primary: Color.lerp(primary, other.primary, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveLight: Color.lerp(positiveLight, other.positiveLight, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onNegative: Color.lerp(onNegative, other.onNegative, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      surfaceAction: Color.lerp(surfaceAction, other.surfaceAction, t)!,
      surfaceDefault: Color.lerp(surfaceDefault, other.surfaceDefault, t)!,
      surfaceAuthButton: Color.lerp(
        surfaceAuthButton,
        other.surfaceAuthButton,
        t,
      )!,
      background: Color.lerp(background, other.background, t)!,
      backgroundInverse: Color.lerp(
        backgroundInverse,
        other.backgroundInverse,
        t,
      )!,
      tabActive: Color.lerp(tabActive, other.tabActive, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      overlayBlack50: Color.lerp(overlayBlack50, other.overlayBlack50, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      sheetDragHandle: Color.lerp(sheetDragHandle, other.sheetDragHandle, t)!,
      onBottomNav: Color.lerp(onBottomNav, other.onBottomNav, t)!,
    );
  }
}
