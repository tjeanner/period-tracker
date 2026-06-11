import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary
  static const Color primary = Color(0xFF800080);
  static const Color primaryLight = Color(0xFFCC80CC);
  static const Color primarySurfaceTint = Color(0xFFF5EAF5);
  static const Color primaryDark = Color(0xFF5C005C);

  // Secondary
  static const Color secondary = Color(0xFFE8729A);
  static const Color secondaryLight = Color(0xFFF5B8CE);
  static const Color secondarySurface = Color(0xFFFDF0F5);

  // Phase colors
  static const Color phaseMenstruation = Color(0xFFD4547A);
  static const Color phaseFollicular = Color(0xFF7986CB);
  static const Color phaseOvulation = Color(0xFFFF8A65);
  static const Color phaseLuteal = Color(0xFFAB47BC);

  // Phase tints (light mode only; dark mode: phaseColor.withValues(alpha: 0.15))
  static const Color phaseMenstruationTint = Color(0xFFFDEDF2);
  static const Color phaseFollicularTint = Color(0xFFEEF0FB);
  static const Color phaseOvulationTint = Color(0xFFFFF0EB);
  static const Color phaseLutealTint = Color(0xFFF8EBF9);

  // Neutrals
  static const Color neutral900 = Color(0xFF1A1225);
  static const Color neutral700 = Color(0xFF4A3D56);
  static const Color neutral500 = Color(0xFF7A6D85);
  static const Color neutral300 = Color(0xFFBDB4C6);
  static const Color neutral100 = Color(0xFFEDE8F2);
  static const Color neutral50 = Color(0xFFFAF7FC);

  // Semantic
  static const Color error = Color(0xFFC62828);
  static const Color warning = Color(0xFFE65100);
  static const Color success = Color(0xFF2E7D32);
  static const Color irregularFlag = Color(0xFFFF5722);

  // Dark mode surfaces
  static const Color darkBackground = Color(0xFF0F0A14);
  static const Color darkSurface = Color(0xFF1C1224);
  static const Color darkSurfaceElevated = Color(0xFF271A33);
  static const Color darkSurfaceHighest = Color(0xFF31224A);
}
