import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // Sonic Noir Core Color Palette
  static const Color background = Color(0xFF131313);
  static const Color oledBackground = Color(0xFF000000);
  static const Color surface = Color(0xFF131313);
  static const Color oledSurface = Color(0xFF0A0A0A);
  static const Color surfaceContainerLow = Color(0xFF1C1B1B);
  static const Color oledSurfaceContainerLow = Color(0xFF111111);
  static const Color surfaceContainer = Color(0xFF201F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353534);
  static const Color primary = Color(0xFFD0BCFF); // Electric Violet
  static const Color onPrimary = Color(0xFF3C0091);
  static const Color primaryContainer = Color(0xFFA078FF);
  static const Color secondary = Color(0xFFFFB95F); // Amber
  static const Color onSecondary = Color(0xFF472A00);
  static const Color onSurface = Color(0xFFE5E2E1);
  static const Color onSurfaceVariant = Color(0xFFCBC3D7);
  static const Color outline = Color(0xFF958EA0);
  static const Color outlineVariant = Color(0xFF494454);
  static const Color error = Color(0xFFFFB4AB);

  // ── Dynamic theme factory ──────────────────────────────────────────────────
  /// Returns the correct [ThemeData] based on the current settings toggles.
  static ThemeData themeFor({required bool isDarkMode, required bool isOledMode}) {
    if (!isDarkMode) return _lightTheme;
    if (isOledMode) return _oledTheme;
    return darkTheme;
  }

  // ── Modern Sonic Noir Dark Theme ───────────────────────────────────────────
  static ThemeData get darkTheme => _buildDark(
        bgColor: background,
        surfColor: surface,
        surfLow: surfaceContainerLow,
      );

  // ── Pure OLED Black Theme ──────────────────────────────────────────────────
  static ThemeData get _oledTheme => _buildDark(
        bgColor: oledBackground,
        surfColor: oledSurface,
        surfLow: oledSurfaceContainerLow,
      );

  // ── Light Theme (fallback when Dark Mode is OFF) ───────────────────────────
  static ThemeData get _lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F3FF),
      colorScheme: const ColorScheme.light(
        background: Color(0xFFF5F3FF),
        onBackground: Color(0xFF1C1B2E),
        surface: Colors.white,
        onSurface: Color(0xFF1C1B2E),
        surfaceVariant: Color(0xFFE8E4F4),
        onSurfaceVariant: Color(0xFF49454F),
        primary: Color(0xFF6750A4),
        onPrimary: Colors.white,
        primaryContainer: Color(0xFFEADDFF),
        secondary: Color(0xFFE65100),
        onSecondary: Colors.white,
        outline: Color(0xFF79747E),
        outlineVariant: Color(0xFFCAC4D0),
        error: Color(0xFFB3261E),
      ),
      textTheme: GoogleFonts.interTextTheme(
        const TextTheme(
          displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -0.96, height: 1.16, color: Color(0xFF1C1B2E)),
          headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -0.32, height: 1.25, color: Color(0xFF1C1B2E)),
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.28, color: Color(0xFF1C1B2E)),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF6750A4)),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF1C1B2E)),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: Color(0xFF1C1B2E)),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4, color: Color(0xFF49454F)),
          labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: Color(0xFF79747E)),
        ),
      ),
    );
  }

  // ── Private dark builder ───────────────────────────────────────────────────
  static ThemeData _buildDark({
    required Color bgColor,
    required Color surfColor,
    required Color surfLow,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgColor,
      colorScheme: ColorScheme.dark(
        background: bgColor,
        onBackground: onSurface,
        surface: surfColor,
        onSurface: onSurface,
        surfaceVariant: surfaceContainerHigh,
        onSurfaceVariant: onSurfaceVariant,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        outline: outline,
        outlineVariant: outlineVariant,
        error: error,
      ),
      textTheme: GoogleFonts.interTextTheme(
        const TextTheme(
          displayLarge: TextStyle(fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -0.96, height: 1.16, color: onSurface),
          headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: -0.32, height: 1.25, color: onSurface),
          headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.28, color: onSurface),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: onSurface),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: onSurface),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4, color: onSurfaceVariant),
          labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: outline),
        ),
      ),
      iconTheme: const IconThemeData(color: primary, size: 24),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: outlineVariant,
        thumbColor: primary,
        overlayColor: primary.withOpacity(0.2),
        trackHeight: 4.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16.0),
      ),
      cardTheme: CardThemeData(
        color: surfLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white10, width: 1),
        ),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: onSurface),
      ),
    );
  }
}
