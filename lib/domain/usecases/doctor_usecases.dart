import '../models/doctor.dart';
import '../repositories/doctor_repository.dart';
import 'appointment_usecases.dart';

/// Use case for registering a new doctor
class RegisterDoctorUseCase {
  final DoctorRepository repository;

  RegisterDoctorUseCase(this.repository);

  Future<Result<String>> call({
    required String name,
    required String email,
    required String phone,
    required String specialization,
    required String licenseNumber,
    required int yearsOfExperience,
    required String department,
  }) async {
    try {
      // Validate input
      if (name.isEmpty ||
          email.isEmpty ||
          phone.isEmpty ||
          specialization.isEmpty ||
          licenseNumber.isEmpty ||
          department.isEmpty) {
        return Result.failure('All required fields cannot be empty');
      }

      if (!_isValidEmail(email)) {
        return Result.failure('Invalid email format');
      }

      if (!_isValidPhone(phone)) {
        return Result.failure('Invalid phone format');
      }

      if (yearsOfExperience < 0) {
        return Result.failure('Years of experience cannot be negative');
      }

      // Check if doctor already exists by license
      final existing = await repository.getDoctorByLicenseNumber(licenseNumber);
      if (existing != null) {
        return Result.failure('Doctor with this license number already exists');
      }

      // Create doctor
      final doctor = Doctor(
        name: name,
        email: email,
        phone: phone,
        specialization: specialization,
        licenseNumber: licenseNumber,
        yearsOfExperience: yearsOfExperience,
        department: department,
      );

      final doctorId = await repository.createDoctor(doctor);
      return Result.success(doctorId);
    } catch (e) {
      return Result.failure('Error registering doctor: $e');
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

/// Use case for updating doctor information
class UpdateDoctorUseCase {
  final DoctorRepository repository;

  UpdateDoctorUseCase(this.repository);

  Future<Result<bool>> call({
    required String doctorId,
    String? name,
    String? email,
    String? phone,
    String? specialization,
    String? department,
    int? yearsOfExperience,
  }) async {
    try {
      final doctor = await repository.getDoctorById(doctorId);
      if (doctor == null) {
        return Result.failure('Doctor not found');
      }

      if (name != null && name.isNotEmpty) doctor.name = name;
      if (email != null && email.isNotEmpty) doctor.email = email;
      if (phone != null && phone.isNotEmpty) doctor.phone = phone;
      if (specialization != null && specialization.isNotEmpty) {
        doctor.updateSpecialization(specialization);
      }
      if (department != null && department.isNotEmpty) {
        doctor.updateDepartment(department);
      }
      if (yearsOfExperience != null && yearsOfExperience >= 0) {
        doctor.yearsOfExperience = yearsOfExperience;
      }

      final success = await repository.updateDoctor(doctor);
      return success
          ? Result.success(true)
          : Result.failure('Failed to update doctor');
    } catch (e) {
      return Result.failure('Error updating doctor: $e');
    }
  }
}

/// Use case for retrieving doctor information
class GetDoctorUseCase {
  final DoctorRepository repository;

  GetDoctorUseCase(this.repository);

  Future<Result<Doctor>> getById(String doctorId) async {
    try {
      final doctor = await repository.getDoctorById(doctorId);
      if (doctor == null) {
        return Result.failure('Doctor not found');
      }
      return Result.success(doctor);
    } catch (e) {
      return Result.failure('Error retrieving doctor: $e');
    }
  }

  Future<Result<List<Doctor>>> getAllDoctors() async {
    try {
      final doctors = await repository.getAllDoctors();
      return Result.success(doctors);
    } catch (e) {
      return Result.failure('Error retrieving doctors: $e');
    }
  }

  Future<Result<List<Doctor>>> getBySpecialization(
      String specialization) async {
    try {
      final doctors =
          await repository.getDoctorsBySpecialization(specialization);
      return Result.success(doctors);
    } catch (e) {
      return Result.failure('Error retrieving doctors: $e');
    }
  }

  Future<Result<List<Doctor>>> getByDepartment(String department) async {
    try {
      final doctors = await repository.getDoctorsByDepartment(department);
      return Result.success(doctors);
    } catch (e) {
      return Result.failure('Error retrieving doctors: $e');
    }
  }

  Future<Result<List<Doctor>>> getAvailable() async {
    try {
      final doctors = await repository.getAvailableDoctors();
      return Result.success(doctors);
    } catch (e) {
      return Result.failure('Error retrieving available doctors: $e');
    }
  }

  Future<Result<List<Doctor>>> searchByName(String name) async {
    try {
      if (name.isEmpty) {
        return Result.failure('Search term cannot be empty');
      }
      final doctors = await repository.searchDoctorsByName(name);
      return Result.success(doctors);
    } catch (e) {
      return Result.failure('Error searching doctors: $e');
    }
  }
}

/// Use case for managing doctor-patient relationships
class ManageDoctorPatientUseCase {
  final DoctorRepository repository;

  ManageDoctorPatientUseCase(this.repository);

  Future<Result<bool>> addPatient(String doctorId, String patientId) async {
    try {
      final success = await repository.addPatientToDoctor(doctorId, patientId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to add patient');
    } catch (e) {
      return Result.failure('Error adding patient: $e');
    }
  }

  Future<Result<bool>> removePatient(String doctorId, String patientId) async {
    try {
      final success =
          await repository.removePatientFromDoctor(doctorId, patientId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to remove patient');
    } catch (e) {
      return Result.failure('Error removing patient: $e');
    }
  }

  Future<Result<List<String>>> getPatients(String doctorId) async {
    try {
      final patients = await repository.getDoctorPatients(doctorId);
      return Result.success(patients);
    } catch (e) {
      return Result.failure('Error retrieving patients: $e');
    }
  }
}

/// Use case for managing doctor appointments
class ManageDoctorAppointmentsUseCase {
  final DoctorRepository repository;

  ManageDoctorAppointmentsUseCase(this.repository);

  Future<Result<bool>> addAppointment(
      String doctorId, String appointmentId) async {
    try {
      final success =
          await repository.addAppointmentToDoctor(doctorId, appointmentId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to add appointment');
    } catch (e) {
      return Result.failure('Error adding appointment: $e');
    }
  }

  Future<Result<bool>> removeAppointment(
      String doctorId, String appointmentId) async {
    try {
      final success =
          await repository.removeAppointmentFromDoctor(doctorId, appointmentId);
      return success
          ? Result.success(true)
          : Result.failure('Failed to remove appointment');
    } catch (e) {
      return Result.failure('Error removing appointment: $e');
    }
  }

  Future<Result<List<String>>> getAppointments(String doctorId) async {
    try {
      final appointments = await repository.getDoctorAppointments(doctorId);
      return Result.success(appointments);
    } catch (e) {
      return Result.failure('Error retrieving appointments: $e');
    }
  }
}
