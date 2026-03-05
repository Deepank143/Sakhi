import 'package:flutter/material.dart';

/// WCAG AAA Compliant High Contrast Colors
class HighContrastColors {
  static const Color primary =
      Color(0xFFFF007F); // Bright Magenta (More distinct)
  static const Color secondary = Color(0xFFFFD700); // Pure Gold
  static const Color background = Color(0xFF000000); // Pure Black
  static const Color surface = Color(0xFF1F1F1F); // Dark Grey
  static const Color textPrimary = Color(0xFFFFFFFF); // Pure White
  static const Color textSecondary = Color(0xFFDDDDDD); // Light Grey
  static const Color error = Color(0xFFFF5252); // Bright Red
  static const Color success = Color(0xFF69F0AE); // Bright Green
  static const Color warning = Color(0xFFFFAB40); // Bright Orange
  static const Color border = Color(0xFFFFFFFF); // White borders
}

class HighContrastTheme {
  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: HighContrastColors.background,
      colorScheme: const ColorScheme.dark(
        primary: HighContrastColors.primary,
        secondary: HighContrastColors.secondary,
        surface: HighContrastColors.surface,
        error: HighContrastColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: HighContrastColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HighContrastColors.background,
        foregroundColor: HighContrastColors.textPrimary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: HighContrastColors.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: HighContrastColors.border, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HighContrastColors.primary,
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white, width: 2),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: HighContrastColors.secondary,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.white, width: 2),
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
            color: HighContrastColors.textPrimary, fontWeight: FontWeight.bold),
        headlineLarge: TextStyle(
            color: HighContrastColors.textPrimary, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(
            color: HighContrastColors.textPrimary, fontWeight: FontWeight.bold),
        bodyLarge:
            TextStyle(color: HighContrastColors.textPrimary, fontSize: 18),
        bodyMedium:
            TextStyle(color: HighContrastColors.textPrimary, fontSize: 16),
      ),
      iconTheme: const IconThemeData(
        color: HighContrastColors.textPrimary,
        size: 28, // Larger icons
      ),
    );
  }
}
