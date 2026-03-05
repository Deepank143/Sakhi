import 'package:hive/hive.dart';

part 'mood_entry.g.dart';

/// Mood entry model for storing daily mood logs
@HiveType(typeId: 1)
class MoodEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final int moodValue; // 1-5 scale

  @HiveField(3)
  final List<String> factors;

  @HiveField(4)
  final String? note;

  MoodEntry({
    required this.id,
    required this.timestamp,
    required this.moodValue,
    this.factors = const [],
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'moodValue': moodValue,
        'factors': factors,
        'note': note,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        moodValue: json['moodValue'] as int,
        factors: List<String>.from(json['factors'] ?? []),
        note: json['note'] as String?,
      );
}
