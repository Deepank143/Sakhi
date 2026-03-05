import '../../../core/constants/app_constants.dart';

/// Cycle calculator for period predictions, fertile window, and PCOS tracking
class CycleCalculator {
  final DateTime lastPeriodDate;
  final int cycleLength;
  final int periodLength;
  final bool hasIrregularCycle;
  final List<DateTime>? pastPeriodDates;

  CycleCalculator({
    required this.lastPeriodDate,
    this.cycleLength = AppConstants.defaultCycleLength,
    this.periodLength = AppConstants.defaultPeriodLength,
    this.hasIrregularCycle = false,
    this.pastPeriodDates,
  });

  /// Get current cycle day (1-indexed)
  int get currentCycleDay {
    final daysSinceLastPeriod =
        DateTime.now().difference(lastPeriodDate).inDays;
    return (daysSinceLastPeriod % cycleLength) + 1;
  }

  /// Get days until next period
  int get daysUntilNextPeriod {
    final nextPeriod = getNextPeriodDate();
    return nextPeriod.difference(DateTime.now()).inDays;
  }

  /// Calculate predicted cycle length based on history or user setting
  int get predictedCycleLength {
    if (pastPeriodDates != null && pastPeriodDates!.length >= 3) {
      final variance = getCycleVariance();
      if (variance != null) {
        // Use average if legitimate history exists
        return variance.averageDays.round();
      }
    }
    return cycleLength;
  }

  /// Get next expected period date
  DateTime getNextPeriodDate() {
    final daysSinceLastPeriod =
        DateTime.now().difference(lastPeriodDate).inDays;
    // Use the predicted length for the future calculation
    final len = predictedCycleLength;
    final cyclesPassed = (daysSinceLastPeriod / len).floor();
    return lastPeriodDate.add(Duration(days: (cyclesPassed + 1) * len));
  }

  /// Get ovulation date for current cycle
  DateTime _getCurrentOvulationDate() {
    final nextPeriod = getNextPeriodDate();
    return nextPeriod.subtract(
      const Duration(days: AppConstants.ovulationBeforePeriod),
    );
  }

  /// Get the RELEVANT ovulation date to display
  /// If today is past the current cycle's ovulation, return next cycle's
  DateTime getOvulationDate() {
    final currentOvulation = _getCurrentOvulationDate();
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final ovulationOnly = DateTime(
        currentOvulation.year, currentOvulation.month, currentOvulation.day);

    // If today is strictly AFTER ovulation, return next cycle's ovulation
    if (todayOnly.isAfter(ovulationOnly)) {
      // Approximate next prediction by adding one cycle length
      // For precision, we could recursively call getNextPeriodDate based on a future anchor,
      // but adding cycleLength is mathematically equivalent for projection.
      return currentOvulation.add(Duration(days: predictedCycleLength));
    }
    return currentOvulation;
  }

  /// Get fertile window start for current cycle
  DateTime _getCurrentFertileWindowStart() {
    return _getCurrentOvulationDate().subtract(const Duration(days: 5));
  }

  /// Get fertile window end for current cycle
  DateTime _getCurrentFertileWindowEnd() {
    return _getCurrentOvulationDate();
  }

  /// Get relevant fertile window START
  DateTime getFertileWindowStart() {
    final end = _getCurrentFertileWindowEnd(); // End is the anchor for "past"
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final endOnly = DateTime(end.year, end.month, end.day);

    if (todayOnly.isAfter(endOnly)) {
      // Window closed, get next cycle's
      return _getCurrentFertileWindowStart()
          .add(Duration(days: predictedCycleLength));
    }
    return _getCurrentFertileWindowStart();
  }

  /// Get relevant fertile window END
  DateTime getFertileWindowEnd() {
    final end = _getCurrentFertileWindowEnd();
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final endOnly = DateTime(end.year, end.month, end.day);

    if (todayOnly.isAfter(endOnly)) {
      return end.add(Duration(days: predictedCycleLength));
    }
    return end;
  }

  /// Check if a date is in the fertile window (Legacy/Stateless check)
  bool isInFertileWindow(DateTime date) {
    // Note: This checks against the CURRENT cycle's calculated window relative to last period.
    // Logic remains same: is the date within [Ovulation-5, Ovulation]
    final ovulation = _getCurrentOvulationDate();
    final start = ovulation.subtract(const Duration(days: 5));
    final end = ovulation;

    final dateOnly = DateTime(date.year, date.month, date.day);
    final startOnly = DateTime(start.year, start.month, start.day);
    final endOnly = DateTime(end.year, end.month, end.day);

    return !dateOnly.isBefore(startOnly) && !dateOnly.isAfter(endOnly);
  }

  /// Check if a date is during period
  bool isPeriodDay(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final periodStart = DateTime(
      lastPeriodDate.year,
      lastPeriodDate.month,
      lastPeriodDate.day,
    );
    final periodEnd = periodStart.add(Duration(days: periodLength - 1));

    // Check current period
    if (!dateOnly.isBefore(periodStart) && !dateOnly.isAfter(periodEnd)) {
      return true;
    }

    // Check predicted periods
    final daysSinceLastPeriod = dateOnly.difference(periodStart).inDays;
    if (daysSinceLastPeriod > 0) {
      final cyclesPassed = daysSinceLastPeriod ~/ cycleLength;
      final predictedStart = periodStart.add(
        Duration(days: cyclesPassed * cycleLength),
      );
      final predictedEnd = predictedStart.add(Duration(days: periodLength - 1));

      if (!dateOnly.isBefore(predictedStart) &&
          !dateOnly.isAfter(predictedEnd)) {
        return true;
      }
    }

    return false;
  }

  /// Get current cycle phase
  CyclePhase get currentPhase {
    final today = DateTime.now();

    if (isPeriodDay(today)) {
      return CyclePhase.menstrual;
    }

    if (isInFertileWindow(today)) {
      return CyclePhase.fertile;
    }

    final ovulation = getOvulationDate();
    if (today.isAfter(ovulation)) {
      return CyclePhase.luteal;
    }

    return CyclePhase.follicular;
  }

  /// Get cycle phase for a specific date (for festival planning)
  String getCurrentPhaseForDate(DateTime date) {
    if (isPeriodDay(date)) {
      return 'period';
    }
    if (isInFertileWindow(date)) {
      return 'fertile';
    }

    // Calculate relative to the cycle for that date
    final daysSinceLastPeriod = date.difference(lastPeriodDate).inDays;
    final cycleDay = (daysSinceLastPeriod % cycleLength) + 1;

    // Ovulation is typically mid-cycle
    final ovulationDay = cycleLength - 14;

    if (cycleDay > ovulationDay) {
      return 'luteal';
    }

    return 'follicular';
  }

  // PCOS/Irregular cycle tracking

  /// Calculate how many days late the period is (for PCOS tracking)
  int get daysLate {
    if (!hasIrregularCycle) return 0;

    final expectedPeriod = lastPeriodDate.add(Duration(days: cycleLength));
    final today = DateTime.now();

    if (today.isAfter(expectedPeriod)) {
      return today.difference(expectedPeriod).inDays;
    }

    return 0;
  }

  /// Check if cycle is dangerously long (over threshold)
  bool get shouldConsultDoctor {
    final daysSinceLastPeriod =
        DateTime.now().difference(lastPeriodDate).inDays;
    return daysSinceLastPeriod > AppConstants.irregularCycleThreshold;
  }

  /// Calculate cycle variance from past periods
  CycleVariance? getCycleVariance() {
    if (pastPeriodDates == null || pastPeriodDates!.length < 3) {
      return null;
    }

    final cycleLengths = <int>[];
    final sortedDates = List<DateTime>.from(pastPeriodDates!)
      ..sort((a, b) => a.compareTo(b));

    for (int i = 1; i < sortedDates.length; i++) {
      cycleLengths.add(sortedDates[i].difference(sortedDates[i - 1]).inDays);
    }

    final minCycle = cycleLengths.reduce((a, b) => a < b ? a : b);
    final maxCycle = cycleLengths.reduce((a, b) => a > b ? a : b);
    final avgCycle = cycleLengths.reduce((a, b) => a + b) / cycleLengths.length;

    return CycleVariance(
      minDays: minCycle,
      maxDays: maxCycle,
      averageDays: avgCycle,
      variance: maxCycle - minCycle,
      isIrregular: (maxCycle - minCycle) > AppConstants.cycleVarianceThreshold,
    );
  }
}

enum CyclePhase {
  menstrual, // Period days
  follicular, // After period, before fertile window
  fertile, // Fertile window including ovulation
  luteal, // After ovulation, before next period
}

class CycleVariance {
  final int minDays;
  final int maxDays;
  final double averageDays;
  final int variance;
  final bool isIrregular;

  CycleVariance({
    required this.minDays,
    required this.maxDays,
    required this.averageDays,
    required this.variance,
    required this.isIrregular,
  });

  String get rangeString => '$minDays-$maxDays days';
}
