import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'appointment.dart';

/// Box name for pregnancy data
const String appointmentBoxName = 'appointments';

/// Pregnancy repository for managing appointments
class PregnancyRepository {
  final Box<Appointment> _appointmentBox;

  PregnancyRepository(this._appointmentBox);

  /// Save a new appointment
  Future<void> saveAppointment(Appointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
  }

  /// Get all appointments
  List<Appointment> getAllAppointments() {
    return _appointmentBox.values.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  /// Get upcoming appointments
  List<Appointment> getUpcomingAppointments() {
    final now = DateTime.now();
    return _appointmentBox.values
        .where((apt) => apt.dateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  /// Get past appointments
  List<Appointment> getPastAppointments() {
    final now = DateTime.now();
    return _appointmentBox.values
        .where((apt) => apt.dateTime.isBefore(now))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  /// Get appointments for a specific month
  List<Appointment> getAppointmentsForMonth(int year, int month) {
    return _appointmentBox.values
        .where(
            (apt) => apt.dateTime.year == year && apt.dateTime.month == month)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  /// Delete an appointment
  Future<void> deleteAppointment(String id) async {
    await _appointmentBox.delete(id);
  }

  /// Update an appointment
  Future<void> updateAppointment(Appointment appointment) async {
    await _appointmentBox.put(appointment.id, appointment);
  }
}

/// Provider for appointment box
final appointmentBoxProvider = Provider<Box<Appointment>>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// Provider for pregnancy repository
final pregnancyRepositoryProvider = Provider<PregnancyRepository>((ref) {
  final box = ref.watch(appointmentBoxProvider);
  return PregnancyRepository(box);
});

/// Provider for all appointments
final appointmentsProvider = Provider<List<Appointment>>((ref) {
  final repository = ref.watch(pregnancyRepositoryProvider);
  return repository.getAllAppointments();
});

/// Provider for upcoming appointments
final upcomingAppointmentsProvider = Provider<List<Appointment>>((ref) {
  final repository = ref.watch(pregnancyRepositoryProvider);
  return repository.getUpcomingAppointments();
});
