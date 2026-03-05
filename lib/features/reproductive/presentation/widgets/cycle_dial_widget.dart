import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/cultural_icons.dart';
import '../../domain/cycle_calculator.dart';

class CycleDialWidget extends StatelessWidget {
  final CycleCalculator calculator;
  final double size;

  const CycleDialWidget({
    super.key,
    required this.calculator,
    this.size = 300,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Mandala Background
          CustomPaint(
            size: Size(size * 0.9, size * 0.9),
            painter: MandalaPainter(
              color: AppColors.primary,
              opacity: 0.1,
            ),
          ),
          // Main Dial
          CustomPaint(
            painter: _CycleDialPainter(
              cycleLength: calculator.cycleLength,
              periodLength: calculator.periodLength,
              currentDay: calculator.currentCycleDay,
              fertileStart: calculator
                      .getFertileWindowStart()
                      .difference(calculator.lastPeriodDate)
                      .inDays +
                  1,
              fertileEnd: calculator
                      .getFertileWindowEnd()
                      .difference(calculator.lastPeriodDate)
                      .inDays +
                  1,
              ovulationDay: calculator
                      .getOvulationDate()
                      .difference(calculator.lastPeriodDate)
                      .inDays +
                  1,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Day',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  Text(
                    '${calculator.currentCycleDay}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getPhaseColor(calculator.currentPhase)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getPhaseName(calculator.currentPhase),
                      style: TextStyle(
                        color: _getPhaseColor(calculator.currentPhase),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPhaseName(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Menstrual';
      case CyclePhase.follicular:
        return 'Follicular';
      case CyclePhase.fertile:
        return 'Fertile';
      case CyclePhase.luteal:
        return 'Luteal';
    }
  }

  Color _getPhaseColor(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return AppColors.period;
      case CyclePhase.follicular:
        return AppColors.primaryLight;
      case CyclePhase.fertile:
        return AppColors.fertility;
      case CyclePhase.luteal:
        return AppColors.primary;
    }
  }
}

class _CycleDialPainter extends CustomPainter {
  final int cycleLength;
  final int periodLength;
  final int currentDay;
  final int fertileStart;
  final int fertileEnd;
  final int ovulationDay;

  _CycleDialPainter({
    required this.cycleLength,
    required this.periodLength,
    required this.currentDay,
    required this.fertileStart,
    required this.fertileEnd,
    required this.ovulationDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 20.0;
    final rect =
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = AppColors.divider.withValues(alpha: 0.3)
      ..strokeCap = StrokeCap.round;

    // Draw background circle
    canvas.drawArc(rect, 0, 2 * pi, false, bgPaint);

    // Helper to convert days to radians
    // -pi/2 is top (12 o'clock)
    double dayToRad(int day) {
      // (day - 1) because day starts at 1
      return -pi / 2 + ((day - 1) / cycleLength) * 2 * pi;
    }

    double sweepRad(int days) {
      return (days / cycleLength) * 2 * pi;
    }

    // Draw Period Arc
    final periodPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = AppColors.period
      ..strokeCap = StrokeCap.butt; // Butt cap for segments

    canvas.drawArc(
        rect, dayToRad(1), sweepRad(periodLength), false, periodPaint);

    // Draw Fertile Arc
    // Note: Fertile window is between fertileStart and fertileEnd
    // If fertileStart > periodLength (usually true)
    if (fertileStart < cycleLength) {
      final fertilePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppColors.fertility
        ..strokeCap = StrokeCap.butt;

      // Calculate duration
      int duration = fertileEnd - fertileStart + 1;
      canvas.drawArc(rect, dayToRad(fertileStart), sweepRad(duration), false,
          fertilePaint);
    }

    // Draw Ovulation Marker (Dot on the arc)
    /*
    final ovPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    // Position for ovulation dot
    // float angle = dayToRad(ovulationDay);
    // ... logic to draw dot
    */

    // Draw Current Day Indicator
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 6
      ..color = AppColors.primary.withValues(alpha: 0.2)
      ..strokeCap = StrokeCap.round;

    // Draw a subtle arc for passed days
    canvas.drawArc(rect, -pi / 2, sweepRad(currentDay), false, progressPaint);

    // Draw knob for current day
    final knobAngle = dayToRad(currentDay);
    final knobRadius = radius - strokeWidth / 2;
    final knobCenter = Offset(
      center.dx + knobRadius * cos(knobAngle),
      center.dy + knobRadius * sin(knobAngle),
    );

    // Knob Shadow
    canvas.drawCircle(
      knobCenter,
      14,
      Paint()..color = AppColors.primary.withValues(alpha: 0.3),
    );

    // Knob Inner
    canvas.drawCircle(
      knobCenter,
      10,
      Paint()..color = AppColors.primary,
    );

    // White dot in knob
    canvas.drawCircle(
      knobCenter,
      4,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
