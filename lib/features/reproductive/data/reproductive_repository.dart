import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'symptom_log.dart';

/// Box name for reproductive health data
const String symptomBoxName = 'symptom_logs';

/// Reproductive health repository for managing symptom logs
class ReproductiveRepository {
  final Box<SymptomLog> _symptomBox;

  ReproductiveRepository(this._symptomBox);

  /// Save a new symptom log
  Future<void> saveSymptomLog(SymptomLog log) async {
    await _symptomBox.put(log.id, log);
  }

  /// Get all symptom logs
  List<SymptomLog> getAllLogs() {
    return _symptomBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get symptom log for a specific date
  SymptomLog? getLogForDate(DateTime date) {
    try {
      return _symptomBox.values.firstWhere((log) {
        return log.date.year == date.year &&
            log.date.month == date.month &&
            log.date.day == date.day;
      });
    } catch (_) {
      return null;
    }
  }

  /// Get logs for a date range
  List<SymptomLog> getLogsInRange(DateTime start, DateTime end) {
    return _symptomBox.values
        .where((log) =>
            log.date.isAfter(start.subtract(const Duration(days: 1))) &&
            log.date.isBefore(end.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Delete a symptom log
  Future<void> deleteLog(String id) async {
    await _symptomBox.delete(id);
  }

  /// Get symptom frequency over last N days
  Map<String, int> getSymptomFrequency(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final logs = _symptomBox.values.where((log) => log.date.isAfter(cutoff));

    final frequency = <String, int>{};
    for (final log in logs) {
      for (final symptom in log.symptoms) {
        frequency[symptom] = (frequency[symptom] ?? 0) + 1;
      }
    }
    return frequency;
  }
}

/// Provider for symptom log box
final symptomBoxProvider = Provider<Box<SymptomLog>>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// Provider for reproductive repository
final reproductiveRepositoryProvider = Provider<ReproductiveRepository>((ref) {
  final box = ref.watch(symptomBoxProvider);
  return ReproductiveRepository(box);
});

/// Provider for all symptom logs
final symptomLogsProvider = Provider<List<SymptomLog>>((ref) {
  final repository = ref.watch(reproductiveRepositoryProvider);
  return repository.getAllLogs();
});
