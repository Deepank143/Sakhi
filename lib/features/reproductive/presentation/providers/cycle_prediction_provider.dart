import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/user_provider.dart';
import '../../domain/cycle_prediction_service.dart';
import '../../data/indian_festivals.dart';

/// Provider for cycle prediction service
final cyclePredictionServiceProvider = Provider<CyclePredictionService>((ref) {
  return CyclePredictionService();
});

/// Provider for current cycle prediction
///
/// Returns null if insufficient data (less than 2 period dates)
final currentPredictionProvider = Provider<CyclePrediction?>((ref) {
  final userProfile = ref.watch(userProfileProvider);

  // Build period dates list from user profile
  final periodDates = <DateTime>[];

  // Add last period date if available
  if (userProfile.lastPeriodDate != null) {
    periodDates.add(userProfile.lastPeriodDate!);

    // Add calculated previous periods based on cycle length
    // This is a simplified approach - in production, we'd store actual period history
    final cycleLength = userProfile.cycleLength;
    final now = DateTime.now();

    // Generate historical dates based on average cycle (for demo purposes)
    // In production, this would come from actual logged period data
    DateTime currentDate = userProfile.lastPeriodDate!;
    while (currentDate.isAfter(now.subtract(const Duration(days: 365)))) {
      currentDate = currentDate.subtract(Duration(days: cycleLength));
      if (currentDate.isAfter(now.subtract(const Duration(days: 365)))) {
        periodDates.add(currentDate);
      }
    }
  }

  // Need at least 2 dates for prediction
  if (periodDates.length < 2) return null;

  final predictionService = ref.watch(cyclePredictionServiceProvider);
  return predictionService.predictNextCycle(periodDates: periodDates);
});

/// Provider for prediction confidence level
final predictionConfidenceProvider = Provider<int>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  return prediction?.confidencePercent ?? 0;
});

/// Provider for prediction message
final predictionMessageProvider = Provider<String>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  if (prediction == null) {
    return 'Log your periods to get AI predictions';
  }

  final service = ref.watch(cyclePredictionServiceProvider);
  return service.getPredictionMessage(prediction);
});

/// Provider for days until predicted period
final daysUntilPredictedPeriodProvider = Provider<int?>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  if (prediction == null) return null;

  return prediction.predictedDate.difference(DateTime.now()).inDays;
});

/// Provider for prediction date range string
final predictionDateRangeProvider = Provider<String?>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  return prediction?.dateRangeString;
});

/// Provider for festival conflict with prediction
///
/// Checks if predicted period falls during a festival (±3 days)
/// Returns the festival if conflict found, null otherwise
final predictedFestivalConflictProvider = Provider<IndianFestival?>((ref) {
  final prediction = ref.watch(currentPredictionProvider);
  if (prediction == null) return null;

  // Check ±3 days around prediction for festivals
  for (int i = -3; i <= 3; i++) {
    final checkDate = prediction.predictedDate.add(Duration(days: i));
    final festival = FestivalService.getFestivalOnDate(checkDate);
    if (festival != null) return festival;
  }
  return null;
});

/// Provider for festival conflict tip
///
/// Returns cycle-aware tip for the conflicting festival
final festivalConflictTipProvider = Provider<String?>((ref) {
  final festival = ref.watch(predictedFestivalConflictProvider);
  if (festival == null) return null;

  // During predicted period, user will be on their period
  return FestivalService.getCycleTip(festival, 'period');
});
