import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sakhi App Color Palette
/// PRD-aligned vibrant Indian-inspired palette
/// Deep Pink (Women's awareness) + Saffron (Indian vibrancy) + Emerald (Health)
class AppColors {
  // Primary Palette - PRD Deep Pink (Women's Health Awareness)
  static const Color primary = Color(0xFFE91E63); // Deep Pink
  static const Color primaryLight = Color(0xFFF48FB1); // Light Pink
  static const Color primaryDark = Color(0xFFC2185B); // Dark Pink

  // Secondary Palette - PRD Saffron (Indian Vibrancy)
  static const Color secondary = Color(0xFFFF9800); // Saffron
  static const Color secondaryLight = Color(0xFFFFCC80); // Light Saffron
  static const Color secondaryDark = Color(0xFFEF6C00); // Deep Saffron

  // Accent Colors - PRD Emerald + Warm
  static const Color accent = Color(0xFF4CAF50); // Emerald Green (Health)
  static const Color accentWarm = Color(0xFFFFE0B2); // Light Saffron wash

  // Privacy/Trust - PRD Navy Blue (NEW)
  static const Color privacy = Color(0xFF1A237E); // Navy Blue

  // Functional Colors - Cycle tracking
  static const Color period = Color(0xFFE91E63); // Deep Pink for period days
  static const Color fertility =
      Color(0xFF4CAF50); // Emerald for fertile window
  static const Color pregnancy = Color(0xFF81C784); // Green for pregnancy
  static const Color ovulation = Color(0xFFFF9800); // Saffron for ovulation day

  // Mental Health Mood Colors
  static const Color moodGreat = Color(0xFF4CAF50); // Emerald
  static const Color moodGood = Color(0xFF8BC34A); // Light green
  static const Color moodNeutral = Color(0xFFFFB300); // Amber
  static const Color moodLow = Color(0xFFFF9800); // Saffron
  static const Color moodBad = Color(0xFFE91E63); // Deep Pink

  // Neutral Palette - PRD Sand/Beige
  static const Color background = Color(0xFFFAF8F5); // Warm off-white
  static const Color surface = Color(0xFFF5F5DC); // Sand/Beige (PRD)
  static const Color textPrimary = Color(0xFF3E2723); // Warm dark brown
  static const Color textSecondary = Color(0xFF795548); // Brown-gray
  static const Color divider = Color(0xFFE8E0D5); // Sand divider

  // Dark Mode - Warm dark with saffron undertones
  static const Color backgroundDark = Color(0xFF1A1510); // Dark warm brown
  static const Color surfaceDark =
      Color(0xFF2D2520); // Dark surface with saffron undertone
  static const Color textPrimaryDark = Color(0xFFFFF8E1); // Cream white (Milk)
  static const Color textSecondaryDark = Color(0xFFD7CCC8); // Warmer gray-brown

  // Status Colors
  static const Color success = Color(0xFF4CAF50); // Emerald
  static const Color warning = Color(0xFFFF9800); // Saffron
  static const Color error = Color(0xFFE91E63); // Deep Pink
  static const Color info = Color(0xFF1A237E); // Navy Blue
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        error: AppColors.error,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: const BorderSide(color: AppColors.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primaryLight,
        secondary: AppColors.secondaryLight,
        tertiary: AppColors.accent,
        error: AppColors.error,
        surface: AppColors.surfaceDark,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,
      textTheme: _textThemeDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primaryLight,
        unselectedItemColor: AppColors.textSecondaryDark,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  static TextTheme get _textTheme {
    // PRD Typography: Noto Sans for headings (Hindi support), Inter for body
    return GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.notoSans(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      headlineLarge: GoogleFonts.notoSans(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      headlineMedium: GoogleFonts.notoSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      titleLarge: GoogleFonts.notoSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      titleMedium: GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  static TextTheme get _textThemeDark {
    // PRD Typography: Noto Sans for headings (Hindi support), Inter for body
    return GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.notoSans(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimaryDark,
      ),
      headlineLarge: GoogleFonts.notoSans(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      headlineMedium: GoogleFonts.notoSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      titleLarge: GoogleFonts.notoSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      titleMedium: GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        color: AppColors.textPrimaryDark,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.textSecondaryDark,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
    );
  }
}
