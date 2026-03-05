import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Responsive Lotus Logo that adapts to screen size
/// Perfect for branding elements, headers, and onboarding screens
class ResponsiveLotusLogo extends StatelessWidget {
  final double? fixedSize;
  final double? maxSize;
  final double? minSize;
  final Color? color;
  final Duration duration;
  final bool animate;

  const ResponsiveLotusLogo({
    super.key,
    this.fixedSize,
    this.maxSize = 120,
    this.minSize = 40,
    this.color,
    this.duration = const Duration(seconds: 3),
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final isTablet = screenSize.width >= 600 && screenSize.width < 1024;
    
    // Calculate responsive size
    double responsiveSize;
    if (fixedSize != null) {
      responsiveSize = fixedSize!;
    } else {
      // Base size on screen width with constraints
      final baseSize = screenSize.width * 0.15; // 15% of screen width
      responsiveSize = baseSize.clamp(minSize ?? 40, maxSize ?? 120);
      
      // Adjust for different screen types
      if (isSmallScreen) {
        responsiveSize = (responsiveSize * 0.8).clamp(minSize ?? 40, 80);
      } else if (isTablet) {
        responsiveSize = (responsiveSize * 0.9).clamp(minSize ?? 40, 100);
      }
    }

    return SizedBox(
      width: responsiveSize,
      height: responsiveSize,
      child: animate
          ? _AnimatedLotusLogo(
              size: responsiveSize,
              color: color ?? AppColors.primary,
              duration: duration,
            )
          : _StaticLotusLogo(
              size: responsiveSize,
              color: color ?? AppColors.primary,
            ),
    );
  }
}

/// Animated version of the lotus logo
class _AnimatedLotusLogo extends StatefulWidget {
  final double size;
  final Color color;
  final Duration duration;

  const _AnimatedLotusLogo({
    required this.size,
    required this.color,
    required this.duration,
  });

  @override
  State<_AnimatedLotusLogo> createState() => _AnimatedLotusLogoState();
}

class _AnimatedLotusLogoState extends State<_AnimatedLotusLogo>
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
          painter: _ResponsiveLotusPainter(
            color: widget.color,
            bloom: _bloomAnimation.value,
            breathe: _breatheAnimation.value,
          ),
        );
      },
    );
  }
}

/// Static version of the lotus logo
class _StaticLotusLogo extends StatelessWidget {
  final double size;
  final Color color;

  const _StaticLotusLogo({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ResponsiveLotusPainter(
        color: color,
        bloom: 0.8, // Partially bloomed for static display
        breathe: 0.2, // Subtle breathing effect
      ),
    );
  }
}

/// Custom painter for responsive lotus design
class _ResponsiveLotusPainter extends CustomPainter {
  final Color color;
  final double bloom;
  final double breathe;

  _ResponsiveLotusPainter({
    required this.color,
    required this.bloom,
    required this.breathe,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.8 + (breathe * 0.2))
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // Scale slightly with breath for organic feel
    final scale = 0.95 + (breathe * 0.05);
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.scale(scale);
    canvas.translate(-w / 2, -h / 2);

    final path = Path();

    // Enhanced blooming control points for better visual appeal
    final centerTopY = h * 0.6 - (h * 0.45 * bloom);

    // Central petal with refined curves
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(
        w * 0.25, h * (0.65 - bloom * 0.15), 
        w * 0.5, centerTopY);
    path.quadraticBezierTo(
        w * 0.75, h * (0.65 - bloom * 0.15), 
        w * 0.5, h * 0.8);

    // Enhanced side petals with more organic spread
    final spreadX = w * 0.35 * bloom;
    final spreadY = h * 0.35 * bloom;

    // Left petal with improved curves
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(
        w * 0.35 - (spreadX * 0.6), h * 0.7 - (spreadY * 0.25),
        w * 0.25 - (spreadX * 0.4), h * 0.4 + (spreadY * 0.15));
    path.quadraticBezierTo(
        w * 0.4, h * 0.55, 
        w * 0.5, h * 0.65);

    // Right petal with improved curves
    path.moveTo(w * 0.5, h * 0.8);
    path.quadraticBezierTo(
        w * 0.65 + (spreadX * 0.6), h * 0.7 - (spreadY * 0.25),
        w * 0.75 + (spreadX * 0.4), h * 0.4 + (spreadY * 0.15));
    path.quadraticBezierTo(
        w * 0.6, h * 0.55, 
        w * 0.5, h * 0.65);

    // Refined base for better stability
    path.moveTo(w * 0.3, h * 0.85);
    path.quadraticBezierTo(w * 0.5, h * 0.92, w * 0.7, h * 0.85);

    canvas.drawPath(path, paint);

    // Enhanced glow effect with better performance
    if (breathe > 0.1) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.25 * breathe)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..isAntiAlias = true;
      canvas.drawPath(path, glowPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ResponsiveLotusPainter oldDelegate) {
    return oldDelegate.bloom != bloom ||
        oldDelegate.breathe != breathe ||
        oldDelegate.color != color;
  }
}
