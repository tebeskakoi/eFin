import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

import 'theme_extensions.dart';
import 'tokens/app_colors.dart';
import 'tokens/app_radii.dart';
import 'tokens/app_spacing.dart';
import 'tokens/app_typography.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    extensions: const [AppCustomColors.light],
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppTypography.fontFamily,

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      surface: AppColors.white,
      shadow: Colors.transparent,
      surfaceTint: Colors.transparent,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.black,
      scrolledUnderElevation: AppSizes.elevationDefault,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.bottomLgAll),
      centerTitle: false,
      titleSpacing: AppSpacing.s32,
      toolbarHeight: AppSizes.appBarHeight,
      titleTextStyle: AppTypography.textH1.copyWith(color: AppColors.black),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      elevation: AppSizes.elevationDefault,
      modalBarrierColor: AppColors.black50,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.topLgAll),
      showDragHandle: false,
    ),

    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.white,
      elevation: AppSizes.elevationDefault,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
      barrierColor: AppColors.black50,
      insetPadding: EdgeInsets.all(AppSpacing.s32),
    ),

    inputDecorationTheme: InputDecorationThemeData(
      hintStyle: AppTypography.textBody.copyWith(
        color: AppColors.nerolacRockslide,
      ),
      hintMaxLines: 1,
      contentPadding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s12,
        horizontal: AppSpacing.s16,
      ),
      filled: true,
      fillColor: AppColors.antiflashWhite,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: AppRadii.smAll,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.black,
        backgroundColor: AppColors.primary,
        elevation: AppSizes.elevationDefault,
        textStyle: AppTypography.button,
        padding: const EdgeInsets.all(AppSpacing.s16),
        minimumSize: Size.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.smAll),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.black,
        iconSize: AppSizes.lIconSize,
        textStyle: AppTypography.buttonSmall,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        minimumSize: AppSizes.minSizeZero,
        side: const BorderSide(
          color: AppColors.primary,
          width: AppSizes.outlinedBorderWidth,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.smAll),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.black,
        textStyle: AppTypography.buttonSmall,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s4,
        ),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.black,
        backgroundColor: AppColors.antiflashWhite,
        minimumSize: Size.zero,
        fixedSize: AppSizes.iconButtonSize,
        padding: EdgeInsets.zero,
      ),
    ),

    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.antiflashWhite;
      }),
      showCheckmark: false,
      labelPadding: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s8,
        horizontal: AppSpacing.s16,
      ),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: AppTypography.textCaption,
      pressElevation: AppSizes.elevationDefault,
    ),
  );
}
