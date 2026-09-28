import 'theme_extensions.dart';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'app_radii.dart';
import 'app_spacing.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppTypography.fontFamily,
    extensions: [AppCustomColors.light],
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

    // Цвета
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      primaryFixed: AppColors.primary,
      onPrimary: AppColors.textPrimary,
      error: AppColors.negative,
      onError: AppColors.bgPrimary,
      errorContainer: AppColors.negative,
      onErrorContainer: AppColors.bgPrimary,
      surface: AppColors.bgPrimary,
      onSurface: AppColors.textPrimary,
      surfaceContainer: AppColors.bgBlocks,
      surfaceContainerHighest: AppColors.bgActions,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.textSecondary,
      shadow: Colors.transparent,
      surfaceTint: Colors.transparent,
      inverseSurface: AppColors.bgEffect,
      onInverseSurface: AppColors.bgPrimary,
      inversePrimary: AppColors.primary,
      scrim: AppColors.bgEffect,
    ),

    textTheme: TextTheme(
      displayLarge: AppTypography.textDdisplayLarge,
      displayMedium: AppTypography.textDisplay,
      displaySmall: AppTypography.textH1,
      titleLarge: AppTypography.textH2,
      titleMedium: AppTypography.textH3,
      titleSmall: AppTypography.textH4,
      bodyLarge: AppTypography.textBodyLarge,
      bodyMedium: AppTypography.textBody,
      bodySmall: AppTypography.textBodySmall,
      labelLarge: AppTypography.caption,
      labelMedium: AppTypography.overline,
      labelSmall: AppTypography.micro,
    ),

    iconTheme: IconThemeData(size: 24, color: AppColors.textPrimary),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textPrimary,
        overlayColor: AppColors.secondary,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconColor: AppColors.textPrimary,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
        elevation: 0,
        padding: EdgeInsets.all(AppSpacing.s4),
        iconSize: 24,
        textStyle: AppTypography.button,
        alignment: AlignmentGeometry.center,
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        backgroundColor: AppColors.bgActions,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        side: BorderSide.none,
        shape: CircleBorder(),
        elevation: 0,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        maximumSize: Size.infinite,
        fixedSize: Size(32, 32),
        iconSize: 24,
        alignment: AlignmentGeometry.center,
      ),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgPrimary,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      toolbarHeight: 56,
      titleSpacing: 32,
      titleTextStyle: AppTypography.textH1.copyWith(
        color: AppColors.textPrimary,
      ),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.vertical(
          bottom: Radius.circular(AppRadii.lg),
        ),
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.bgPrimary,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      modalBarrierColor: AppColors.bgEffect,
      dragHandleColor: AppColors.textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.vertical(
          top: Radius.circular(AppRadii.lg),
        ),
      ),
      elevation: 0,
      showDragHandle: true,
      dragHandleSize: Size(160, 4),
    ),

    inputDecorationTheme: InputDecorationThemeData(
      hintStyle: AppTypography.textBody.copyWith(
        color: AppColors.textSecondary,
        letterSpacing: 0,
      ),
      hintFadeDuration: Duration(milliseconds: 200),
      hintMaxLines: 1,
      errorStyle: AppTypography.textBodySmall.copyWith(
        color: AppColors.negative,
      ),
      filled: true,
      fillColor: AppColors.bgActions,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: AppRadii.smAll,
      ),
      contentPadding: EdgeInsets.symmetric(
        vertical: AppSpacing.s3,
        horizontal: AppSpacing.s4,
      ),
    ),

    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary;
        }
        return AppColors.bgActions;
      }),
      elevation: 0,
      pressElevation: 0,
      shape: StadiumBorder(),
      side: BorderSide.none,
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.s2,
        horizontal: AppSpacing.s4
      ),
      labelPadding: EdgeInsets.symmetric(
        vertical: AppSpacing.s0,
        horizontal: AppSpacing.s0
      ),
      labelStyle: AppTypography.caption.copyWith(color: AppColors.textPrimary),
      secondaryLabelStyle: AppTypography.captionBold.copyWith(color: AppColors.textPrimary),
      showCheckmark: false,
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        side: BorderSide.none,
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s1),
        textStyle: AppTypography.buttonSmall,
        alignment: Alignment.center,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        overlayColor: AppColors.secondary,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        side: BorderSide(
          color: AppColors.primary,
          width: 1.0,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
        elevation: 0,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
        iconSize: 32,
        textStyle: AppTypography.buttonSmall,
        alignment: AlignmentGeometry.center,
      ),
    )
  );
}
