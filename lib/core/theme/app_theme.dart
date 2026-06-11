import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppSpacing {
  static const double baseUnit = 8;
  static const double screenHorizontalPadding = 20;
  static const double sectionGap = 24;
  static const double componentGap = 12;
  static const double denseGap = 8;
  static const double cardInternalPadding = 16;
  static const double sheetInternalPadding = 20;
}

abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 9999;
}

abstract final class AppTheme {
  static const _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySurfaceTint,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.secondarySurface,
    onSecondaryContainer: AppColors.neutral900,
    surface: AppColors.neutral50,
    onSurface: AppColors.neutral900,
    onSurfaceVariant: AppColors.neutral700,
    error: AppColors.error,
    onError: Colors.white,
    outline: AppColors.neutral300,
    outlineVariant: AppColors.neutral100,
  );

  static const _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primaryLight,
    onPrimary: AppColors.darkBackground,
    primaryContainer: AppColors.primaryDark,
    onPrimaryContainer: AppColors.primaryLight,
    secondary: AppColors.secondary,
    onSecondary: AppColors.darkBackground,
    secondaryContainer: AppColors.neutral700,
    onSecondaryContainer: AppColors.neutral100,
    surface: AppColors.darkSurface,
    onSurface: AppColors.neutral100,
    onSurfaceVariant: AppColors.neutral300,
    error: AppColors.error,
    onError: Colors.white,
    outline: AppColors.neutral500,
    outlineVariant: AppColors.neutral700,
  );

  static ThemeData _base(ColorScheme colorScheme) => ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        textTheme: AppTextStyles.textTheme,
        cardTheme: const CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        chipTheme: const ChipThemeData(
          shape: StadiumBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
            ),
          ),
        ),
      );

  static ThemeData light() => _base(_lightColorScheme);

  static ThemeData dark() => _base(_darkColorScheme).copyWith(
        scaffoldBackgroundColor: AppColors.darkBackground,
      );
}
