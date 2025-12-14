import 'dart:convert';
import 'dart:io';
import '../../domain/models/patient.dart';

/// Local data source for patients using JSON file storage
class PatientLocalDataSource {
  final String filePath;

  PatientLocalDataSource(this.filePath);

  /// Load all patients from JSON file
  Future<List<Patient>> loadPatients() async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        await file.writeAsString(jsonEncode({'patients': []}));
        return [];
      }

      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      final patientsList = json['patients'] as List<dynamic>? ?? [];

      return patientsList
          .map((item) => Patient.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error loading patients: $e');
    }
  }

  /// Save patients to JSON file
  Future<void> savePatients(List<Patient> patients) async {
    try {
      final file = File(filePath);
      final jsonData = {
        'patients': patients.map((p) => p.toJson()).toList(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      await file.writeAsString(jsonEncode(jsonData));
    } catch (e) {
      throw Exception('Error saving patients: $e');
    }
  }

  /// Add a single patient
  Future<void> addPatient(Patient patient) async {
    try {
      final patients = await loadPatients();
      patients.add(patient);
      await savePatients(patients);
    } catch (e) {
      throw Exception('Error adding patient: $e');
    }
  }

  /// Update a single patient
  Future<bool> updatePatient(Patient patient) async {
    try {
      final patients = await loadPatients();
      final index = patients.indexWhere((p) => p.id == patient.id);
      if (index == -1) return false;

      patients[index] = patient;
      await savePatients(patients);
      return true;
    } catch (e) {
      throw Exception('Error updating patient: $e');
    }
  }

  /// Delete a patient
  Future<bool> deletePatient(String id) async {
    try {
      final patients = await loadPatients();
      final initialLength = patients.length;
      patients.removeWhere((p) => p.id == id);

      if (patients.length < initialLength) {
        await savePatients(patients);
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Error deleting patient: $e');
    }
  }
}
