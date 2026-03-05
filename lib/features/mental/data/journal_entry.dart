import 'package:hive/hive.dart';

part 'journal_entry.g.dart';

/// Journal entry model for storing daily journal entries
@HiveType(typeId: 2)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String? title;

  @HiveField(3)
  final String content;

  JournalEntry({
    required this.id,
    required this.timestamp,
    this.title,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'title': title,
        'content': content,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        title: json['title'] as String?,
        content: json['content'] as String,
      );
}
