import 'package:flutter_riverpod/flutter_riverpod.dart';

class TelemedicineService {
  Future<void> bookAppointment(String doctorId, DateTime slot) async {
    // Stub implementation
    await Future.delayed(const Duration(seconds: 1));
    // In real app: Call functions.httpsCallable('bookAppointment')
  }

  Future<List<String>> getAvailableDoctors() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return ['Dr. Anjali', 'Dr. Priya', 'Dr. Sharma'];
  }
}

final telemedicineServiceProvider = Provider((ref) => TelemedicineService());
