import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated Lotus Bloom for splash screens and loading states
class LotusLoadingAnimation extends StatefulWidget {
  final double size;
  final Color? color;
  final Duration duration;

  const LotusLoadingAnimation({
    super.key,
    this.size = 100,
    this.color,
    this.duration = const Duration(seconds: 2),
  });

  @override
  State<LotusLoadingAnimation> createState() => _LotusLoadingAnimationState();
}

class _LotusLoadingAnimationState extends State<LotusLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bloomAnimation;
  late Animation<double> _breatheAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _bloomAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
    );

    _breatheAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _AnimatedLotusPainter(
            color: widget.color ?? AppColors.primary,
            bloom: _bloomAnimation.value,
            breathe: _breatheAnimation.value,
          ),
        );
      },
    );
  }
}

class _AnimatedLotusPainter extends CustomPainter {
  final Color color;
  final double bloom; // 0.0 to 1.0 (closed to open)
  final double breathe; // 0.0 to 1.0 (subtle scale/glow)

  _AnimatedLotusPainter({
    required this.color,
    required this.bloom,
    required this.breathe,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.8 + (breathe * 0.2))
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Scale slightly with breath
    final scale = 0.9 + (breathe * 0.1);
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.scale(scale);
    canvas.translate(-w / 2, -h / 2);

    final path = Path();

    // Blooming control points
    // Closed state: petals clustered near center/bottom
    // Open state: petals spread out

    // Central Petal
    // Top point moves up
    final centerTopY = h * 0.6 - (h * 0.5 * bloom);

    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(
        w * 0.2, h * (0.6 - bloom * 0.2), w * 0.5, centerTopY);
    path.quadraticBezierTo(w * 0.8, h * (0.6 - bloom * 0.2), w * 0.5, h * 0.8);

    // Side petals unfold outward
    final spreadX = w * 0.3 * bloom;
    final spreadY = h * 0.3 * bloom;

    // Left Petal
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.3 - (spreadX * 0.5), h * 0.7 - (spreadY * 0.2),
        w * 0.2 - (spreadX * 0.5), h * 0.4 + (spreadY * 0.1));
    path.quadraticBezierTo(w * 0.35, h * 0.5, w * 0.5, h * 0.65);

    // Right Petal
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(w * 0.7 + (spreadX * 0.5), h * 0.7 - (spreadY * 0.2),
        w * 0.8 + (spreadX * 0.5), h * 0.4 + (spreadY * 0.1));
    path.quadraticBezierTo(w * 0.65, h * 0.5, w * 0.5, h * 0.65);

    // Base
    path.moveTo(w * 0.25, h * 0.85);
    path.quadraticBezierTo(w * 0.5, h * 0.95, w * 0.75, h * 0.85);

    canvas.drawPath(path, paint);

    // Glow effect
    if (breathe > 0) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.3 * breathe)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawPath(path, glowPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnimatedLotusPainter oldDelegate) {
    return oldDelegate.bloom != bloom ||
        oldDelegate.breathe != breathe ||
        oldDelegate.color != color;
  }
}
