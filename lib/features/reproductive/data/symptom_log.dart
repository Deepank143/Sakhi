import 'package:hive/hive.dart';

part 'symptom_log.g.dart';

/// Symptom log model for storing daily symptom entries
@HiveType(typeId: 3)
class SymptomLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final List<String> symptoms;

  @HiveField(3)
  final String? notes;

  SymptomLog({
    required this.id,
    required this.date,
    required this.symptoms,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'symptoms': symptoms,
        'notes': notes,
      };

  factory SymptomLog.fromJson(Map<String, dynamic> json) => SymptomLog(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        symptoms: List<String>.from(json['symptoms'] ?? []),
        notes: json['notes'] as String?,
      );
}
