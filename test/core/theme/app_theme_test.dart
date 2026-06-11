import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/core/theme/app_colors.dart';
import 'package:period_tracker/core/theme/app_text_styles.dart';
import 'package:period_tracker/core/theme/app_theme.dart';

void main() {
  group('AppColors', () {
    test('primary is #800080', () {
      expect(AppColors.primary, const Color(0xFF800080));
    });

    test('darkSurface is #1C1224', () {
      expect(AppColors.darkSurface, const Color(0xFF1C1224));
    });
  });

  group('AppTheme', () {
    test('light() has Brightness.light', () {
      final theme = AppTheme.light();
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('dark() has Brightness.dark', () {
      final theme = AppTheme.dark();
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('light() uses Material 3', () {
      expect(AppTheme.light().useMaterial3, isTrue);
    });

    test('dark() uses Material 3', () {
      expect(AppTheme.dark().useMaterial3, isTrue);
    });

    test('dark() primary is AppColors.primaryLight', () {
      expect(AppTheme.dark().colorScheme.primary, AppColors.primaryLight);
    });

    test('dark() surface is AppColors.darkSurface', () {
      expect(AppTheme.dark().colorScheme.surface, AppColors.darkSurface);
    });

    test('dark() scaffoldBackgroundColor is AppColors.darkBackground', () {
      expect(AppTheme.dark().scaffoldBackgroundColor, AppColors.darkBackground);
    });
  });

  group('AppTextStyles', () {
    test('displayLarge fontSize is 57', () {
      expect(AppTextStyles.displayLarge.fontSize, 57);
    });

    test('headlineLarge fontWeight is w700', () {
      expect(AppTextStyles.headlineLarge.fontWeight, FontWeight.w700);
    });

    test('displayLarge fontFamily is Nunito', () {
      expect(AppTextStyles.displayLarge.fontFamily, 'Nunito');
    });
  });

  group('AppSpacing', () {
    test('screenHorizontalPadding is 20.0', () {
      expect(AppSpacing.screenHorizontalPadding, 20.0);
    });

    test('baseUnit is 8.0', () {
      expect(AppSpacing.baseUnit, 8.0);
    });
  });

  group('AppRadius', () {
    test('pill is 9999.0', () {
      expect(AppRadius.pill, 9999.0);
    });

    test('lg is 16.0', () {
      expect(AppRadius.lg, 16.0);
    });
  });
}
