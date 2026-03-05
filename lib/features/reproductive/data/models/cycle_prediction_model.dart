import 'package:hive/hive.dart';

part 'cycle_prediction_model.g.dart';

/// Hive model for storing cycle predictions with persistence
@HiveType(typeId: 10)
class CyclePredictionModel extends HiveObject {
  /// Predicted date for next period start
  @HiveField(0)
  DateTime predictedDate;

  /// Actual date (filled in when period is logged)
  @HiveField(1)
  DateTime? actualDate;

  /// Confidence percentage (0-100)
  @HiveField(2)
  int confidencePercent;

  /// Predicted cycle length in days
  @HiveField(3)
  int predictedCycleLength;

  /// Variance range (±days)
  @HiveField(4)
  int varianceRange;

  /// When this prediction was created
  @HiveField(5)
  DateTime createdAt;

  CyclePredictionModel({
    required this.predictedDate,
    this.actualDate,
    required this.confidencePercent,
    required this.predictedCycleLength,
    required this.varianceRange,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Get prediction accuracy in days (null if no actual date)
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

  /// Mark prediction with actual period date
  void recordActualDate(DateTime actual) {
    actualDate = actual;
    save(); // Hive auto-save
  }
}

/// Hive model for storing period history
@HiveType(typeId: 11)
class PeriodRecordModel extends HiveObject {
  /// Start date of the period
  @HiveField(0)
  DateTime startDate;

  /// End date of the period (optional)
  @HiveField(1)
  DateTime? endDate;

  /// Length of the cycle (days since last period)
  @HiveField(2)
  int? cycleLength;

  /// Notes for this period
  @HiveField(3)
  String? notes;

  /// Flow intensity (1-5)
  @HiveField(4)
  int? flowIntensity;

  PeriodRecordModel({
    required this.startDate,
    this.endDate,
    this.cycleLength,
    this.notes,
    this.flowIntensity,
  });

  /// Calculate period length in days
  int? get periodLength {
    if (endDate == null) return null;
    return endDate!.difference(startDate).inDays + 1;
  }
}

/// Hive model for prediction settings
@HiveType(typeId: 12)
class PredictionSettingsModel extends HiveObject {
  /// Whether AI predictions are enabled
  @HiveField(0)
  bool enableSmartPredictions;

  /// Notification days before predicted period
  @HiveField(1)
  int notifyDaysBefore;

  /// Whether to show confidence percentage
  @HiveField(2)
  bool showConfidence;

  /// Last updated timestamp
  @HiveField(3)
  DateTime lastUpdated;

  PredictionSettingsModel({
    this.enableSmartPredictions = true,
    this.notifyDaysBefore = 3,
    this.showConfidence = true,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();
}
