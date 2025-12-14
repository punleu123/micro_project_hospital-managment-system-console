import '../models/patient.dart';

/// Abstract repository interface for patient operations
/// Implements repository pattern for data abstraction
abstract class PatientRepository {
  /// Create a new patient
  Future<String> createPatient(Patient patient);

  /// Get patient by ID
  Future<Patient?> getPatientById(String id);

  /// Get all patients
  Future<List<Patient>> getAllPatients();

  /// Get active patients
  Future<List<Patient>> getActivePatients();

  /// Search patients by name
  Future<List<Patient>> searchPatientsByName(String name);

  /// Get patients by email
  Future<Patient?> getPatientByEmail(String email);

  /// Update patient
  Future<bool> updatePatient(Patient patient);

  /// Delete patient
  Future<bool> deletePatient(String id);

  /// Add appointment to patient
  Future<bool> addAppointmentToPatient(String patientId, String appointmentId);

  /// Remove appointment from patient
  Future<bool> removeAppointmentFromPatient(
      String patientId, String appointmentId);

  /// Get patient appointment history
  Future<List<String>> getPatientAppointments(String patientId);

  /// Get total number of patients
  Future<int> getPatientCount();
}
