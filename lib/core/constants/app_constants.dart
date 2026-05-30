import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // Sonic Noir Spacing Scale
  static const double containerMargin = 24.0;
  static const double gutter = 16.0;
  static const double stackSm = 8.0;
  static const double stackMd = 16.0;
  static const double stackLg = 32.0;
  static const double sectionGap = 48.0;

  // Modern Rounded Corners
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;

  // Premium Soft Glow Drop Shadows (depth effects)
  static List<BoxShadow> primaryGlow(Color primaryColor) => [
        BoxShadow(
          color: primaryColor.withOpacity(0.15),
          offset: const Offset(0, 8),
          blurRadius: 24,
        ),
      ];

  static List<BoxShadow> accentGlow(Color accentColor) => [
        BoxShadow(
          color: accentColor.withOpacity(0.1),
          offset: const Offset(0, 4),
          blurRadius: 16,
        ),
      ];
}
