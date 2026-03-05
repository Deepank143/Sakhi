import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Celebration effects for milestones (Confetti, Rangoli reveal)
class CelebrationEffects {
  /// Show a confetti burst overlay
  static void showConfetti(BuildContext context) {
    OverlayState? overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _ConfettiWidget(
        onFinished: () {
          overlayEntry.remove();
        },
      ),
    );

    overlayState.insert(overlayEntry);
  }

  /// Show a Rangoli reveal animation (circular expansion)
  static void showRangoli(BuildContext context) {
    OverlayState? overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _RangoliRevealWidget(
        onFinished: () {
          overlayEntry.remove();
        },
      ),
    );

    overlayState.insert(overlayEntry);
  }
}

class _RangoliRevealWidget extends StatefulWidget {
  final VoidCallback onFinished;

  const _RangoliRevealWidget({required this.onFinished});

  @override
  State<_RangoliRevealWidget> createState() => _RangoliRevealWidgetState();
}

class _RangoliRevealWidgetState extends State<_RangoliRevealWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward().then((_) => widget.onFinished());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _opacityAnimation,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: CustomPaint(
                  size: const Size(300, 300),
                  // Using inline painter for simplicity or could import MandalaPainter
                  painter: _SimpleRangoliPainter(color: AppColors.secondary),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SimpleRangoliPainter extends CustomPainter {
  final Color color;

  _SimpleRangoliPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Simple geometric Rangoli pattern
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;

      // Draw petals
      final petalPath = Path();
      petalPath.moveTo(center.dx, center.dy);

      final p1 = Offset(center.dx + radius * 0.5 * cos(angle - 0.2),
          center.dy + radius * 0.5 * sin(angle - 0.2));
      final p2 = Offset(
          center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      final p3 = Offset(center.dx + radius * 0.5 * cos(angle + 0.2),
          center.dy + radius * 0.5 * sin(angle + 0.2));

      petalPath.quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
      petalPath.quadraticBezierTo(p3.dx, p3.dy, center.dx, center.dy);

      canvas.drawPath(petalPath, paint);

      // Dots
      canvas.drawCircle(
          Offset(center.dx + radius * 0.7 * cos(angle + pi / 8),
              center.dy + radius * 0.7 * sin(angle + pi / 8)),
          4.0,
          Paint()..color = color.withValues(alpha: 0.8));
    }

    // Center flower
    canvas.drawCircle(
        center,
        radius * 0.2,
        paint
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: 0.3));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConfettiWidget extends StatefulWidget {
  final VoidCallback onFinished;

  const _ConfettiWidget({required this.onFinished});

  @override
  State<_ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<_ConfettiWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Generate particles
    for (int i = 0; i < 50; i++) {
      _particles.add(_generateParticle());
    }

    _controller.forward().then((_) => widget.onFinished());
  }

  _Particle _generateParticle() {
    final color = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      Colors.blue,
      Colors.purple,
    ][_random.nextInt(5)];

    return _Particle(
      color: color,
      x: 0.5, // Start from center-ish (will be full width random)
      y: -0.1, // Start above screen
      speedX: (_random.nextDouble() - 0.5) * 0.02,
      speedY: _random.nextDouble() * 0.03 + 0.01,
      size: _random.nextDouble() * 8 + 4,
      rotation: _random.nextDouble() * 2 * pi,
      rotationSpeed: (_random.nextDouble() - 0.5) * 0.2,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ConfettiPainter(
              particles: _particles,
              progress: _controller.value,
              random: _random,
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  Color color;
  double x; // 0.0 to 1.0 (relative to width)
  double y; // 0.0 to 1.0 (relative to height)
  double speedX;
  double speedY;
  double size;
  double rotation;
  double rotationSpeed;

  _Particle({
    required this.color,
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Random random;

  _ConfettiPainter({
    required this.particles,
    required this.progress,
    required this.random,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Update position (rudimentary physics in paint loop for simplicity)
      // Note: Ideally this should be in logic, but valid for simple visual effect
      particle.x += particle.speedX;
      particle.y += particle.speedY + (0.001 * progress); // Gravity
      particle.rotation += particle.rotationSpeed;

      // Draw
      final paint = Paint()
        ..color = particle.color.withValues(
            alpha: 1.0 - (progress * progress * progress)); // Fade out at end

      canvas.save();
      final dx = particle.x * size.width;
      final dy = particle.y < -0.1 ? -10.0 : particle.y * size.height;

      canvas.translate(dx, dy);
      canvas.rotate(particle.rotation);

      // Draw confetti shape (rect)
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size * 0.6),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
