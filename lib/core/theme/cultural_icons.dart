import 'dart:math';
import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Cultural Icons and Painters for Sakhi (Indian Context)
class CulturalIcons {
  /// Returns a Lotus icon widget (Reproductive Health)
  static Widget lotus({double size = 24, Color? color}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LotusPainter(color: color ?? AppColors.primary),
    );
  }

  /// Returns a Diya/Lamp icon widget (Mental Wellness)
  static Widget diya({double size = 24, Color? color}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _DiyaPainter(color: color ?? AppColors.secondary),
    );
  }

  /// Returns a Kolam pattern icon (South Indian Aesthetics)
  /// Returns a Kolam pattern icon (South Indian Aesthetics)
  static Widget kolam({double size = 24, Color? color}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _KolamPainter(color: color ?? AppColors.primary),
    );
  }

  /// Returns a Peacock feather icon (National Bird / Beauty)
  static Widget peacock({double size = 24, Color? color}) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PeacockPainter(color: color ?? AppColors.primary),
    );
  }
}

/// A subtle Mandala background pattern painter
class MandalaPainter extends CustomPainter {
  final Color color;
  final double opacity;

  MandalaPainter({
    this.color = AppColors.primary,
    this.opacity = 0.05,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw concentric circles/petals
    for (int i = 0; i < 8; i++) {
      final angle = (i * pi / 4);
      final petalCenter = Offset(
        center.dx + (radius * 0.5) * cos(angle),
        center.dy + (radius * 0.5) * sin(angle),
      );
      canvas.drawCircle(petalCenter, radius * 0.3, paint);
    }

    canvas.drawCircle(center, radius * 0.2, paint); // Inner circle
    canvas.drawCircle(center, radius * 0.8, paint); // Outer circle
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LotusPainter extends CustomPainter {
  final Color color;

  _LotusPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    final path = Path();

    // Central Petal
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.2, h * 0.4, w * 0.5, h * 0.1);
    path.quadraticBezierTo(w * 0.8, h * 0.4, w * 0.5, h * 0.8);

    // Left Petal
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.1, h * 0.6, w * 0.2, h * 0.3);
    path.quadraticBezierTo(w * 0.35, h * 0.5, w * 0.5, h * 0.6);

    // Right Petal
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.9, h * 0.6, w * 0.8, h * 0.3);
    path.quadraticBezierTo(w * 0.65, h * 0.5, w * 0.5, h * 0.6);

    // Base
    path.moveTo(w * 0.2, h * 0.85);
    path.quadraticBezierTo(w * 0.5, h * 0.95, w * 0.8, h * 0.85);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DiyaPainter extends CustomPainter {
  final Color color;

  _DiyaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Base (Lamp)
    final basePath = Path();
    basePath.moveTo(w * 0.2, h * 0.6);
    basePath.quadraticBezierTo(w * 0.5, h * 0.9, w * 0.8, h * 0.6);
    basePath.lineTo(w * 0.2, h * 0.6);
    canvas.drawPath(basePath, paint);

    // Flame (Inner Light)
    final flamePaint = Paint()
      ..color = color.withValues(alpha: 0.7) // Slightly lighter/translucent
      ..style = PaintingStyle.fill;

    final flamePath = Path();
    flamePath.moveTo(w * 0.5, h * 0.55);
    flamePath.quadraticBezierTo(w * 0.3, h * 0.35, w * 0.5, h * 0.1);
    flamePath.quadraticBezierTo(w * 0.7, h * 0.35, w * 0.5, h * 0.55);
    canvas.drawPath(flamePath, flamePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KolamPainter extends CustomPainter {
  final Color color;

  _KolamPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Grid points (dots)
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // 3x3 Grid pattern logic (simplified)
    // Center
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), 2, dotPaint);
    // Corners
    canvas.drawCircle(Offset(w * 0.2, h * 0.2), 2, dotPaint);
    canvas.drawCircle(Offset(w * 0.8, h * 0.2), 2, dotPaint);
    canvas.drawCircle(Offset(w * 0.2, h * 0.8), 2, dotPaint);
    canvas.drawCircle(Offset(w * 0.8, h * 0.8), 2, dotPaint);

    // Curved loops around dots (Infinite loop pattern)
    final path = Path();

    // Loop 1
    path.moveTo(w * 0.5, h * 0.2);
    path.quadraticBezierTo(w * 0.8, h * 0.2, w * 0.8, h * 0.5);
    path.quadraticBezierTo(w * 0.8, h * 0.8, w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.2, h * 0.8, w * 0.2, h * 0.5);
    path.quadraticBezierTo(w * 0.2, h * 0.2, w * 0.5, h * 0.2);

    canvas.drawPath(path, paint);

    // Loop 2 (Interwoven)
    final path2 = Path();
    path2.moveTo(w * 0.5, h * 0.1);
    path2.lineTo(w * 0.5, h * 0.9);
    path2.moveTo(w * 0.1, h * 0.5);
    path2.lineTo(w * 0.9, h * 0.5);
    // Use lighter stroke for variation
    canvas.drawPath(
        path2,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RangoliBorderPainter extends CustomPainter {
  final Color color;

  RangoliBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    // Draw decorative triangles along top border
    final w = size.width;
    const triangleSize = 10.0;
    final count = (w / triangleSize).floor();

    final path = Path();
    for (int i = 0; i < count; i++) {
      final x = i * triangleSize;
      path.moveTo(x, 0);
      path.lineTo(x + triangleSize / 2, triangleSize / 2);
      path.lineTo(x + triangleSize, 0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PeacockPainter extends CustomPainter {
  final Color color;

  _PeacockPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Stem
    final stemPath = Path();
    stemPath.moveTo(w * 0.5, h);
    stemPath.quadraticBezierTo(w * 0.5, h * 0.6, w * 0.8, h * 0.2);
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Eye (Blue/Green center)
    final eyeCenter = Offset(w * 0.8, h * 0.2);

    // Outer plumage (Green)
    canvas.drawOval(
      Rect.fromCenter(center: eyeCenter, width: w * 0.6, height: h * 0.4),
      Paint()..color = color.withValues(alpha: 0.3),
    );

    // Inner plumage (Teal)
    canvas.drawOval(
      Rect.fromCenter(center: eyeCenter, width: w * 0.4, height: h * 0.25),
      Paint()..color = color.withValues(alpha: 0.6),
    );

    // Eye center (Deep Blue usually, but using passed color)
    canvas.drawCircle(eyeCenter, w * 0.08, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
