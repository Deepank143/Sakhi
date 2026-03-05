import 'package:flutter/material.dart';

/// Neumorphism and Glassmorphism styling utilities
class AppStyles {
  // Neumorphic shadows for light mode (PRD sand/beige tones)
  static List<BoxShadow> neumorphicLight({
    double intensity = 1.0,
    double offset = 8.0,
  }) {
    return [
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.9 * intensity),
        offset: Offset(-offset, -offset),
        blurRadius: offset * 2,
      ),
      BoxShadow(
        color: const Color(0xFFD5CDBD)
            .withValues(alpha: 0.5 * intensity), // Sand shadow
        offset: Offset(offset, offset),
        blurRadius: offset * 2,
      ),
    ];
  }

  // Neumorphic shadows for dark mode (PRD warm brown tones)
  static List<BoxShadow> neumorphicDark({
    double intensity = 1.0,
    double offset = 8.0,
  }) {
    return [
      BoxShadow(
        color: const Color(0xFF3D352A)
            .withValues(alpha: 0.5 * intensity), // Warm brown highlight
        offset: Offset(-offset, -offset),
        blurRadius: offset * 2,
      ),
      BoxShadow(
        color: const Color(0xFF0D0A07)
            .withValues(alpha: 0.7 * intensity), // Deep brown shadow
        offset: Offset(offset, offset),
        blurRadius: offset * 2,
      ),
    ];
  }

  // Glassmorphism decoration
  static BoxDecoration glassmorphism({
    Color? color,
    double opacity = 0.15,
    double blurRadius = 20,
    double borderRadius = 24,
  }) {
    return BoxDecoration(
      color: (color ?? Colors.white).withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.2),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: blurRadius,
          spreadRadius: -5,
        ),
      ],
    );
  }

  // Soft card decoration for healthcare apps
  static BoxDecoration softCard({
    required Color color,
    double borderRadius = 20,
    bool isDark = false,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.85),
        ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: isDark
          ? neumorphicDark()
          : [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.8),
                blurRadius: 20,
                offset: const Offset(-5, -5),
              ),
            ],
    );
  }

  // Elevated card with subtle shadow
  static BoxDecoration elevatedCard({
    Color? backgroundColor,
    double borderRadius = 16,
    double elevation = 4,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? Colors.white,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: elevation * 2,
          offset: Offset(0, elevation),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: elevation,
          offset: Offset(0, elevation / 2),
        ),
      ],
    );
  }

  // Pressed/active state for neumorphic buttons
  static BoxDecoration neumorphicPressed({
    Color? backgroundColor,
    double borderRadius = 16,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? const Color(0xFFF0F4F8),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFD1D9E6).withValues(alpha: 0.4),
          offset: const Offset(2, 2),
          blurRadius: 4,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.5),
          offset: const Offset(-2, -2),
          blurRadius: 4,
        ),
      ],
    );
  }

  // Gradient backgrounds for hero sections
  static LinearGradient heroGradient({
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        primaryColor,
        secondaryColor,
        primaryColor.withValues(alpha: 0.9),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  // Dark mode specific gradient with Saffron undertones (PRD cultural alignment)
  static const LinearGradient darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2D2520), // Surface Dark
      Color(0xFF1A1510), // Background Dark
    ],
    stops: [0.0, 1.0],
  );
}
