import 'dart:math';

/// Represents a single cycle record for prediction calculations
class CycleRecord {
  final DateTime startDate;
  final int cycleLength;
  final DateTime? endDate;

  CycleRecord({
    required this.startDate,
    required this.cycleLength,
    this.endDate,
  });

  /// Create from two consecutive period start dates
  factory CycleRecord.fromDates(DateTime start, DateTime nextStart) {
    return CycleRecord(
      startDate: start,
      cycleLength: nextStart.difference(start).inDays,
      endDate: nextStart.subtract(const Duration(days: 1)),
    );
  }
}

/// Result of a cycle prediction
class CyclePrediction {
  /// Predicted date for next period start
  final DateTime predictedDate;

  /// Actual date (filled in when period is logged)
  final DateTime? actualDate;

  /// Confidence percentage (0-100)
  final int confidencePercent;

  /// Predicted cycle length in days
  final int predictedCycleLength;

  /// Variance range (±days)
  final int varianceRange;

  /// When this prediction was made
  final DateTime createdAt;

  CyclePrediction({
    required this.predictedDate,
    this.actualDate,
    required this.confidencePercent,
    required this.predictedCycleLength,
    required this.varianceRange,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Get prediction accuracy (only valid if actualDate is set)
  int? get accuracyDays {
    if (actualDate == null) return null;
    return (actualDate!.difference(predictedDate).inDays).abs();
  }

  /// Check if prediction was accurate (within variance range)
  bool? get wasAccurate {
    final accuracy = accuracyDays;
    if (accuracy == null) return null;
    return accuracy <= varianceRange;
  }

  /// Get formatted date range string
  String get dateRangeString {
    final startRange = predictedDate.subtract(Duration(days: varianceRange));
    final endRange = predictedDate.add(Duration(days: varianceRange));
    return '${_formatDate(startRange)} - ${_formatDate(endRange)}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  /// Copy with actual date recorded
  CyclePrediction withActualDate(DateTime actual) {
    return CyclePrediction(
      predictedDate: predictedDate,
      actualDate: actual,
      confidencePercent: confidencePercent,
      predictedCycleLength: predictedCycleLength,
      varianceRange: varianceRange,
      createdAt: createdAt,
    );
  }
}

/// AI-powered cycle prediction service using Weighted Moving Average
///
/// Weights recent cycles more heavily for better predictions:
/// - Most recent cycle: 40%
/// - 2nd most recent: 30%
/// - 3rd most recent: 20%
/// - 4th most recent: 10%
class CyclePredictionService {
  /// Default weights for last 4 cycles (most recent first)
  static const List<double> defaultWeights = [0.40, 0.30, 0.20, 0.10];

  /// Minimum cycles required for prediction
  static const int minCyclesForPrediction = 2;

  /// Maximum cycles to consider
  static const int maxCyclesToConsider = 6;

  /// Default cycle length for first-time users
  static const int defaultCycleLength = 28;

  /// Predict next cycle using Weighted Moving Average algorithm
  ///
  /// Returns null if insufficient history (less than 2 cycles)
  CyclePrediction? predictNextCycle({
    required List<DateTime> periodDates,
    DateTime? fromDate,
  }) {
    // Need at least 2 dates to calculate 1 cycle
    if (periodDates.length < 2) {
      return null;
    }

    // Sort dates (most recent last)
    final sortedDates = List<DateTime>.from(periodDates)
      ..sort((a, b) => a.compareTo(b));

    // Calculate cycle lengths from dates
    final cycleLengths = <int>[];
    for (int i = 1; i < sortedDates.length; i++) {
      final length = sortedDates[i].difference(sortedDates[i - 1]).inDays;
      // Filter out unrealistic cycle lengths
      if (length >= 18 && length <= 60) {
        cycleLengths.add(length);
      }
    }

    if (cycleLengths.isEmpty) {
      return null;
    }

    // Calculate weighted average
    final predictedLength = _calculateWeightedAverage(cycleLengths);

    // Calculate variance for confidence
    final variance = _calculateVariance(cycleLengths);
    final confidence = _calculateConfidence(
      cycleCount: cycleLengths.length,
      variance: variance,
    );

    // Calculate predicted date
    final lastPeriod = sortedDates.last;
    final predictedDate = lastPeriod.add(Duration(days: predictedLength));

    // Variance range is typically 1-3 days based on history
    final varianceRange = _calculateVarianceRange(variance);

    return CyclePrediction(
      predictedDate: predictedDate,
      confidencePercent: confidence,
      predictedCycleLength: predictedLength,
      varianceRange: varianceRange,
    );
  }

  /// Calculate Weighted Moving Average of cycle lengths
  int _calculateWeightedAverage(List<int> cycleLengths) {
    if (cycleLengths.isEmpty) return defaultCycleLength;
    if (cycleLengths.length == 1) return cycleLengths.first;

    // Take last N cycles (most recent first for weighting)
    final recentCycles =
        cycleLengths.reversed.take(maxCyclesToConsider).toList();

    // Apply weights
    double weightedSum = 0;
    double totalWeight = 0;

    for (int i = 0; i < recentCycles.length; i++) {
      final weight = i < defaultWeights.length
          ? defaultWeights[i]
          : 0.05; // Small weight for older cycles
      weightedSum += recentCycles[i] * weight;
      totalWeight += weight;
    }

    return (weightedSum / totalWeight).round();
  }

  /// Calculate standard deviation of cycle lengths
  double _calculateVariance(List<int> cycleLengths) {
    if (cycleLengths.length < 2) return 0;

    final mean = cycleLengths.reduce((a, b) => a + b) / cycleLengths.length;
    final squaredDiffs = cycleLengths.map((x) => pow(x - mean, 2));
    final variance = squaredDiffs.reduce((a, b) => a + b) / cycleLengths.length;

    return sqrt(variance);
  }

  /// Calculate confidence score (0-100)
  ///
  /// Factors:
  /// - More cycles = higher confidence (up to +30%)
  /// - Lower variance = higher confidence
  /// - Base confidence: 50%
  int _calculateConfidence({
    required int cycleCount,
    required double variance,
  }) {
    // Base confidence
    int confidence = 50;

    // Add confidence for more data (+10% per cycle, max +30%)
    final cycleBonus = min(cycleCount - 1, 3) * 10;
    confidence += cycleBonus;

    // Deduct for high variance (-5% per day of SD above 2)
    if (variance > 2) {
      final variancePenalty = ((variance - 2) * 5).round();
      confidence -= variancePenalty;
    } else {
      // Bonus for very regular cycles
      confidence += 10;
    }

    // Clamp to valid range
    return confidence.clamp(10, 95);
  }

  /// Calculate prediction range (±days) based on variance
  int _calculateVarianceRange(double variance) {
    if (variance <= 1) return 1;
    if (variance <= 2) return 2;
    if (variance <= 4) return 3;
    return 4;
  }

  /// Calculate overall prediction accuracy from history
  double calculateAccuracyScore(List<CyclePrediction> predictions) {
    final completedPredictions =
        predictions.where((p) => p.actualDate != null).toList();

    if (completedPredictions.isEmpty) return 0;

    final accuratePredictions =
        completedPredictions.where((p) => p.wasAccurate == true).length;

    return (accuratePredictions / completedPredictions.length) * 100;
  }

  /// Get prediction status message for UI
  String getPredictionMessage(CyclePrediction prediction) {
    if (prediction.confidencePercent >= 80) {
      return 'High confidence based on your regular cycles';
    } else if (prediction.confidencePercent >= 60) {
      return 'Based on your last ${prediction.predictedCycleLength ~/ 7 * 7 > 0 ? "few" : "recent"} cycles';
    } else if (prediction.confidencePercent >= 40) {
      return 'Your cycles vary - prediction may shift';
    } else {
      return 'More data needed for accurate predictions';
    }
  }
}
