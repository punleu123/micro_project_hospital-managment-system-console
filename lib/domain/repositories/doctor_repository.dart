import '../models/doctor.dart';

/// Abstract repository interface for doctor operations
/// Implements repository pattern for data abstraction
abstract class DoctorRepository {
  /// Create a new doctor
  Future<String> createDoctor(Doctor doctor);

  /// Get doctor by ID
  Future<Doctor?> getDoctorById(String id);

  /// Get all doctors
  Future<List<Doctor>> getAllDoctors();

  /// Get active doctors
  Future<List<Doctor>> getActiveDoctors();

  /// Get doctors by specialization
  Future<List<Doctor>> getDoctorsBySpecialization(String specialization);

  /// Get doctors by department
  Future<List<Doctor>> getDoctorsByDepartment(String department);

  /// Get available doctors
  Future<List<Doctor>> getAvailableDoctors();

  /// Search doctors by name
  Future<List<Doctor>> searchDoctorsByName(String name);

  /// Get doctor by license number
  Future<Doctor?> getDoctorByLicenseNumber(String licenseNumber);

  /// Update doctor
  Future<bool> updateDoctor(Doctor doctor);

  /// Delete doctor
  Future<bool> deleteDoctor(String id);

  /// Add patient to doctor
  Future<bool> addPatientToDoctor(String doctorId, String patientId);

  /// Remove patient from doctor
  Future<bool> removePatientFromDoctor(String doctorId, String patientId);

  /// Add appointment to doctor
  Future<bool> addAppointmentToDoctor(String doctorId, String appointmentId);

  /// Remove appointment from doctor
  Future<bool> removeAppointmentFromDoctor(
      String doctorId, String appointmentId);

  /// Get doctor's patients
  Future<List<String>> getDoctorPatients(String doctorId);

  /// Get doctor's appointments
  Future<List<String>> getDoctorAppointments(String doctorId);

  /// Get total number of doctors
  Future<int> getDoctorCount();

  /// Get doctors by experience level (years)
  Future<List<Doctor>> getDoctorsByExperience(int minYears);
}
