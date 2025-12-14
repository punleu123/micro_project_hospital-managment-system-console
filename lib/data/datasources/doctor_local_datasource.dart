import 'dart:convert';
import 'dart:io';
import '../../domain/models/doctor.dart';

/// Local data source for doctors using JSON file storage
class DoctorLocalDataSource {
  final String filePath;

  DoctorLocalDataSource(this.filePath);

  /// Load all doctors from JSON file
  Future<List<Doctor>> loadDoctors() async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        await file.writeAsString(jsonEncode({'doctors': []}));
        return [];
      }

      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      final doctorsList = json['doctors'] as List<dynamic>? ?? [];

      return doctorsList
          .map((item) => Doctor.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error loading doctors: $e');
    }
  }

  /// Save doctors to JSON file
  Future<void> saveDoctors(List<Doctor> doctors) async {
    try {
      final file = File(filePath);
      final jsonData = {
        'doctors': doctors.map((d) => d.toJson()).toList(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      await file.writeAsString(jsonEncode(jsonData));
    } catch (e) {
      throw Exception('Error saving doctors: $e');
    }
  }

  /// Add a single doctor
  Future<void> addDoctor(Doctor doctor) async {
    try {
      final doctors = await loadDoctors();
      doctors.add(doctor);
      await saveDoctors(doctors);
    } catch (e) {
      throw Exception('Error adding doctor: $e');
    }
  }

  /// Update a single doctor
  Future<bool> updateDoctor(Doctor doctor) async {
    try {
      final doctors = await loadDoctors();
      final index = doctors.indexWhere((d) => d.id == doctor.id);
      if (index == -1) return false;

      doctors[index] = doctor;
      await saveDoctors(doctors);
      return true;
    } catch (e) {
      throw Exception('Error updating doctor: $e');
    }
  }

  /// Delete a doctor
  Future<bool> deleteDoctor(String id) async {
    try {
      final doctors = await loadDoctors();
      final initialLength = doctors.length;
      doctors.removeWhere((d) => d.id == id);

      if (doctors.length < initialLength) {
        await saveDoctors(doctors);
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Error deleting doctor: $e');
    }
  }
}
