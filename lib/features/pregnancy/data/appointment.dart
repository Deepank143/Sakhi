import 'package:hive/hive.dart';

part 'appointment.g.dart';

/// Appointment type enum
@HiveType(typeId: 5)
enum AppointmentType {
  @HiveField(0)
  scan,
  @HiveField(1)
  checkup,
  @HiveField(2)
  other,
}

/// Appointment model for storing pregnancy appointments
@HiveType(typeId: 4)
class Appointment extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime dateTime;

  @HiveField(3)
  final String? doctor;

  @HiveField(4)
  final String? notes;

  @HiveField(5)
  final AppointmentType type;

  Appointment({
    required this.id,
    required this.title,
    required this.dateTime,
    this.doctor,
    this.notes,
    this.type = AppointmentType.checkup,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateTime': dateTime.toIso8601String(),
        'doctor': doctor,
        'notes': notes,
        'type': type.index,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        title: json['title'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        doctor: json['doctor'] as String?,
        notes: json['notes'] as String?,
        type: AppointmentType.values[json['type'] as int? ?? 1],
      );
}
