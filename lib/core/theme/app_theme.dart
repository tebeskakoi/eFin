import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

import 'theme_extensions.dart';
import 'tokens/app_radii.dart';
import 'tokens/app_spacing.dart';
import 'tokens/app_typography.dart';

class AppTheme {
  static ThemeData get light =>
      _build(brightness: Brightness.light, colors: AppCustomColors.light);

  static ThemeData get dark =>
      _build(brightness: Brightness.dark, colors: AppCustomColors.dark);

  static ThemeData _build({
    required Brightness brightness,
    required AppCustomColors colors,
  }) {
    return ThemeData(
      extensions: [colors],
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamily,

      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: brightness,
        surface: colors.background,
        shadow: Colors.transparent,
        surfaceTint: Colors.transparent,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        scrolledUnderElevation: AppSizes.elevationDefault,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.bottomLgAll),
        centerTitle: false,
        toolbarHeight: AppSizes.appBarHeight,
        titleTextStyle: AppTypography.textH1.copyWith(
          color: colors.textPrimary,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.background,
        elevation: AppSizes.elevationDefault,
        modalBarrierColor: colors.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.topLgAll),
        showDragHandle: false,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colors.background,
        elevation: AppSizes.elevationDefault,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
        barrierColor: colors.scrim,
        insetPadding: const EdgeInsets.all(AppSpacing.s32),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        hintStyle: AppTypography.textBody.copyWith(color: colors.textSecondary),
        hintMaxLines: 1,
        contentPadding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s12,
          horizontal: AppSpacing.s16,
        ),
        filled: true,
        fillColor: colors.surfaceAction,
        border: const OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: AppRadii.smAll,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          backgroundColor: colors.primary,
          elevation: AppSizes.elevationDefault,
          textStyle: AppTypography.button,
          padding: const EdgeInsets.all(AppSpacing.s16),
          minimumSize: Size.zero,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.smAll),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          iconSize: AppSizes.lIconSize,
          textStyle: AppTypography.buttonSmall,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          minimumSize: AppSizes.minSizeZero,
          side: BorderSide(
            color: colors.primary,
            width: AppSizes.outlinedBorderWidth,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.smAll),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textPrimary,
          textStyle: AppTypography.buttonSmall,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s4,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.textPrimary,
          backgroundColor: colors.surfaceAction,
          minimumSize: Size.zero,
          fixedSize: AppSizes.iconButtonSize,
          padding: EdgeInsets.zero,
        ),
      ),

      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return colors.surfaceAction;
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
}
