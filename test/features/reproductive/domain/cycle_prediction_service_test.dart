import 'package:flutter_test/flutter_test.dart';
import 'package:sakhi/features/reproductive/domain/cycle_prediction_service.dart';

void main() {
  late CyclePredictionService service;

  setUp(() {
    service = CyclePredictionService();
  });

  group('CyclePredictionService', () {
    group('predictNextCycle', () {
      test('returns null when less than 2 period dates provided', () {
        // Arrange
        final periodDates = [DateTime(2026, 1, 1)];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNull);
      });

      test('returns prediction with regular 28-day cycles', () {
        // Arrange
        final periodDates = [
          DateTime(2025, 10, 1), // Cycle 1
          DateTime(2025, 10, 29), // Cycle 2 (28 days)
          DateTime(2025, 11, 26), // Cycle 3 (28 days)
          DateTime(2025, 12, 24), // Cycle 4 (28 days)
        ];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNotNull);
        expect(prediction!.predictedCycleLength, equals(28));
        expect(prediction.confidencePercent, greaterThanOrEqualTo(70));
        expect(prediction.varianceRange, lessThanOrEqualTo(2));
      });

      test('returns prediction with irregular cycles', () {
        // Arrange
        final periodDates = [
          DateTime(2025, 10, 1), // Start
          DateTime(2025, 10, 29), // 28 days
          DateTime(2025, 11, 30), // 32 days
          DateTime(2025, 12, 26), // 26 days
          DateTime(2026, 1, 25), // 30 days
        ];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNotNull);
        expect(prediction!.predictedCycleLength, greaterThanOrEqualTo(26));
        expect(prediction.predictedCycleLength, lessThanOrEqualTo(32));
        // Confidence varies based on variance calculation
        expect(prediction.confidencePercent, lessThanOrEqualTo(85));
        expect(prediction.varianceRange, greaterThanOrEqualTo(2));
      });

      test('weights recent cycles more heavily', () {
        // Arrange - early cycles are 35 days, recent cycles are 28 days
        final periodDates = [
          DateTime(2025, 1, 1), // Start
          DateTime(2025, 2, 5), // 35 days (older - should have less weight)
          DateTime(2025, 3, 12), // 35 days (older - should have less weight)
          DateTime(2025, 4, 9), // 28 days (recent - should have more weight)
          DateTime(2025, 5, 7), // 28 days (most recent - highest weight)
        ];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNotNull);
        // Should be closer to 28 than 35 due to weighting
        expect(prediction!.predictedCycleLength, lessThanOrEqualTo(31));
      });

      test('filters out unrealistic cycle lengths', () {
        // Arrange - includes a "bad" 5-day cycle (likely data error)
        final periodDates = [
          DateTime(2025, 10, 1),
          DateTime(2025, 10, 6), // 5 days - unrealistic, should be filtered
          DateTime(2025, 11, 3), // 28 days
          DateTime(2025, 12, 1), // 28 days
        ];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNotNull);
        expect(prediction!.predictedCycleLength, equals(28));
      });

      test('calculates predicted date correctly', () {
        // Arrange
        final lastPeriod = DateTime(2026, 1, 1);
        final periodDates = [
          DateTime(2025, 11, 6), // 28 days before Dec 4
          DateTime(2025, 12, 4), // 28 days before Jan 1
          lastPeriod,
        ];

        // Act
        final prediction = service.predictNextCycle(periodDates: periodDates);

        // Assert
        expect(prediction, isNotNull);
        expect(prediction!.predictedDate.isAfter(lastPeriod), isTrue);

        // Should be approximately 28 days from last period
        final daysDiff = prediction.predictedDate.difference(lastPeriod).inDays;
        expect(daysDiff, closeTo(28, 2));
      });
    });

    group('confidence calculation', () {
      test('higher confidence with more cycles', () {
        // Arrange
        final twoCycles = [
          DateTime(2025, 11, 1),
          DateTime(2025, 11, 29),
          DateTime(2025, 12, 27),
        ];

        final fourCycles = [
          DateTime(2025, 9, 6),
          DateTime(2025, 10, 4),
          DateTime(2025, 11, 1),
          DateTime(2025, 11, 29),
          DateTime(2025, 12, 27),
        ];

        // Act
        final predictionWith2 =
            service.predictNextCycle(periodDates: twoCycles);
        final predictionWith4 =
            service.predictNextCycle(periodDates: fourCycles);

        // Assert
        expect(predictionWith2, isNotNull);
        expect(predictionWith4, isNotNull);
        expect(
          predictionWith4!.confidencePercent,
          greaterThan(predictionWith2!.confidencePercent),
        );
      });

      test('lower confidence with high variance', () {
        // Arrange
        final regularCycles = [
          DateTime(2025, 10, 1),
          DateTime(2025, 10, 29), // 28 days
          DateTime(2025, 11, 26), // 28 days
          DateTime(2025, 12, 24), // 28 days
        ];

        final irregularCycles = [
          DateTime(2025, 10, 1),
          DateTime(2025, 10, 26), // 25 days
          DateTime(2025, 11, 30), // 35 days
          DateTime(2025, 12, 28), // 28 days
        ];

        // Act
        final regularPrediction =
            service.predictNextCycle(periodDates: regularCycles);
        final irregularPrediction =
            service.predictNextCycle(periodDates: irregularCycles);

        // Assert
        expect(regularPrediction, isNotNull);
        expect(irregularPrediction, isNotNull);
        expect(
          regularPrediction!.confidencePercent,
          greaterThan(irregularPrediction!.confidencePercent),
        );
      });

      test('confidence is clamped between 10 and 95', () {
        // Arrange
        final manyRegularCycles = [
          DateTime(2025, 1, 1),
          DateTime(2025, 1, 29),
          DateTime(2025, 2, 26),
          DateTime(2025, 3, 26),
          DateTime(2025, 4, 23),
          DateTime(2025, 5, 21),
          DateTime(2025, 6, 18),
        ];

        // Act
        final prediction =
            service.predictNextCycle(periodDates: manyRegularCycles);

        // Assert
        expect(prediction, isNotNull);
        expect(prediction!.confidencePercent, lessThanOrEqualTo(95));
        expect(prediction.confidencePercent, greaterThanOrEqualTo(10));
      });
    });

    group('CyclePrediction class', () {
      test('dateRangeString formats correctly', () {
        // Arrange
        final prediction = CyclePrediction(
          predictedDate: DateTime(2026, 1, 25),
          confidencePercent: 80,
          predictedCycleLength: 28,
          varianceRange: 2,
        );

        // Act
        final dateRange = prediction.dateRangeString;

        // Assert
        expect(dateRange, contains('Jan 23'));
        expect(dateRange, contains('Jan 27'));
      });

      test('wasAccurate returns true when within variance', () {
        // Arrange
        final prediction = CyclePrediction(
          predictedDate: DateTime(2026, 1, 25),
          confidencePercent: 80,
          predictedCycleLength: 28,
          varianceRange: 2,
        ).withActualDate(DateTime(2026, 1, 26)); // 1 day off

        // Assert
        expect(prediction.wasAccurate, isTrue);
        expect(prediction.accuracyDays, equals(1));
      });

      test('wasAccurate returns false when outside variance', () {
        // Arrange
        final prediction = CyclePrediction(
          predictedDate: DateTime(2026, 1, 25),
          confidencePercent: 80,
          predictedCycleLength: 28,
          varianceRange: 2,
        ).withActualDate(DateTime(2026, 1, 30)); // 5 days off

        // Assert
        expect(prediction.wasAccurate, isFalse);
        expect(prediction.accuracyDays, equals(5));
      });
    });

    group('calculateAccuracyScore', () {
      test('returns correct accuracy percentage', () {
        // Arrange
        final predictions = [
          CyclePrediction(
            predictedDate: DateTime(2025, 10, 25),
            confidencePercent: 80,
            predictedCycleLength: 28,
            varianceRange: 2,
          ).withActualDate(DateTime(2025, 10, 26)), // Accurate
          CyclePrediction(
            predictedDate: DateTime(2025, 11, 22),
            confidencePercent: 80,
            predictedCycleLength: 28,
            varianceRange: 2,
          ).withActualDate(DateTime(2025, 11, 30)), // Not accurate
          CyclePrediction(
            predictedDate: DateTime(2025, 12, 20),
            confidencePercent: 80,
            predictedCycleLength: 28,
            varianceRange: 2,
          ).withActualDate(DateTime(2025, 12, 21)), // Accurate
        ];

        // Act
        final accuracy = service.calculateAccuracyScore(predictions);

        // Assert - 2 out of 3 accurate = 66.67%
        expect(accuracy, closeTo(66.67, 1));
      });

      test('returns 0 when no completed predictions', () {
        // Arrange
        final predictions = [
          CyclePrediction(
            predictedDate: DateTime(2026, 1, 25),
            confidencePercent: 80,
            predictedCycleLength: 28,
            varianceRange: 2,
          ), // No actual date
        ];

        // Act
        final accuracy = service.calculateAccuracyScore(predictions);

        // Assert
        expect(accuracy, equals(0));
      });
    });
  });
}
