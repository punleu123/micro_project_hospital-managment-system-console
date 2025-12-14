import '../models/patient.dart';
import '../repositories/patient_repository.dart';
import 'appointment_usecases.dart';

/// Use case for registering a new patient
class RegisterPatientUseCase {
  final PatientRepository repository;

  RegisterPatientUseCase(this.repository);

  Future<Result<String>> call({
    required String name,
    required String email,
    required String phone,
    required String medicalHistory,
  }) async {
    try {
      // Validate input
      if (name.isEmpty || email.isEmpty || phone.isEmpty) {
        return Result.failure('Name, email, and phone cannot be empty');
      }

      if (!_isValidEmail(email)) {
        return Result.failure('Invalid email format');
      }

      if (!_isValidPhone(phone)) {
        return Result.failure('Invalid phone format');
      }

      // Check if patient already exists
      final existing = await repository.getPatientByEmail(email);
      if (existing != null) {
        return Result.failure('Patient with this email already exists');
      }

      // Create patient
      final patient = Patient(
        name: name,
        email: email,
        phone: phone,
        medicalHistory: medicalHistory,
      );

      final patientId = await repository.createPatient(patient);
      return Result.success(patientId);
    } catch (e) {
      return Result.failure('Error registering patient: $e');
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    return RegExp(r'^\d{10,}$').hasMatch(phone.replaceAll(RegExp(r'\D'), ''));
  }
}

/// Use case for updating patient information
class UpdatePatientUseCase {
  final PatientRepository repository;

  UpdatePatientUseCase(this.repository);

  Future<Result<bool>> call({
    required String patientId,
    String? name,
    String? email,
    String? phone,
    String? medicalHistory,
  }) async {
    try {
      final patient = await repository.getPatientById(patientId);
      if (patient == null) {
        return Result.failure('Patient not found');
      }

      if (name != null && name.isNotEmpty) patient.name = name;
      if (email != null && email.isNotEmpty) patient.email = email;
      if (phone != null && phone.isNotEmpty) patient.phone = phone;
      if (medicalHistory != null && medicalHistory.isNotEmpty) {
        patient.updateMedicalHistory(medicalHistory);
      }

      final success = await repository.updatePatient(patient);
      return success
          ? Result.success(true)
          : Result.failure('Failed to update patient');
    } catch (e) {
      return Result.failure('Error updating patient: $e');
    }
  }
}

/// Use case for retrieving patient information
class GetPatientUseCase {
  final PatientRepository repository;

  GetPatientUseCase(this.repository);

  Future<Result<Patient>> getById(String patientId) async {
    try {
      final patient = await repository.getPatientById(patientId);
      if (patient == null) {
        return Result.failure('Patient not found');
      }
      return Result.success(patient);
    } catch (e) {
      return Result.failure('Error retrieving patient: $e');
    }
  }

  Future<Result<List<Patient>>> getAllPatients() async {
    try {
      final patients = await repository.getAllPatients();
      return Result.success(patients);
    } catch (e) {
      return Result.failure('Error retrieving patients: $e');
    }
  }

  Future<Result<List<Patient>>> searchByName(String name) async {
    try {
      if (name.isEmpty) {
        return Result.failure('Search term cannot be empty');
      }
      final patients = await repository.searchPatientsByName(name);
      return Result.success(patients);
    } catch (e) {
      return Result.failure('Error searching patients: $e');
    }
  }
}

/// Use case for managing patient appointments
class ManagePatientAppointmentsUseCase {
  final PatientRepository repository;

  ManagePatientAppointmentsUseCase(this.repository);

  Future<Result<bool>> addAppointment(
      String patientId, String appointmentId) async {
    try {
      final success =
          await repository.addAppointmentToPatient(patientId, appointmentId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to add appointment');
    } catch (e) {
      return Result.failure('Error adding appointment: $e');
    }
  }

  Future<Result<bool>> removeAppointment(
      String patientId, String appointmentId) async {
    try {
      final success = await repository.removeAppointmentFromPatient(
          patientId, appointmentId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to remove appointment');
    } catch (e) {
      return Result.failure('Error removing appointment: $e');
    }
  }

  Future<Result<List<String>>> getAppointments(String patientId) async {
    try {
      final appointments = await repository.getPatientAppointments(patientId);
      return Result.success(appointments);
    } catch (e) {
      return Result.failure('Error retrieving appointments: $e');
    }
  }
}
