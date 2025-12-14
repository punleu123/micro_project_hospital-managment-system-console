import '../../domain/models/doctor.dart';
import '../../domain/repositories/doctor_repository.dart';
import '../datasources/doctor_local_datasource.dart';

/// Implementation of DoctorRepository using local JSON storage
class DoctorRepositoryImpl implements DoctorRepository {
  final DoctorLocalDataSource localDataSource;

  // Cache for doctors
  List<Doctor>? _doctorCache;

  DoctorRepositoryImpl(this.localDataSource);

  /// Get or load doctors (with caching)
  Future<List<Doctor>> _getDoctors() async {
    _doctorCache ??= await localDataSource.loadDoctors();
    return _doctorCache!;
  }

  @override
  Future<String> createDoctor(Doctor doctor) async {
    await localDataSource.addDoctor(doctor);
    _doctorCache = null; // Invalidate cache
    return doctor.id;
  }

  @override
  Future<Doctor?> getDoctorById(String id) async {
    final doctors = await _getDoctors();
    try {
      return doctors.firstWhere((doctor) => doctor.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Doctor>> getAllDoctors() async {
    return await _getDoctors();
  }

  @override
  Future<List<Doctor>> getActiveDoctors() async {
    final doctors = await _getDoctors();
    return doctors.where((doctor) => doctor.isActive).toList();
  }

  @override
  Future<List<Doctor>> getDoctorsBySpecialization(String specialization) async {
    final doctors = await _getDoctors();
    return doctors
        .where((doctor) =>
            doctor.specialization.toLowerCase() == specialization.toLowerCase())
        .toList();
  }

  @override
  Future<List<Doctor>> getDoctorsByDepartment(String department) async {
    final doctors = await _getDoctors();
    return doctors
        .where((doctor) =>
            doctor.department.toLowerCase() == department.toLowerCase())
        .toList();
  }

  @override
  Future<List<Doctor>> getAvailableDoctors() async {
    final doctors = await _getDoctors();
    return doctors
        .where((doctor) => doctor.isAvailable && doctor.isActive)
        .toList();
  }

  @override
  Future<List<Doctor>> searchDoctorsByName(String name) async {
    final doctors = await _getDoctors();
    return doctors
        .where(
            (doctor) => doctor.name.toLowerCase().contains(name.toLowerCase()))
        .toList();
  }

  @override
  Future<Doctor?> getDoctorByLicenseNumber(String licenseNumber) async {
    final doctors = await _getDoctors();
    try {
      return doctors
          .firstWhere((doctor) => doctor.licenseNumber == licenseNumber);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateDoctor(Doctor doctor) async {
    final success = await localDataSource.updateDoctor(doctor);
    if (success) {
      _doctorCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> deleteDoctor(String id) async {
    final success = await localDataSource.deleteDoctor(id);
    if (success) {
      _doctorCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> addPatientToDoctor(String doctorId, String patientId) async {
    final doctor = await getDoctorById(doctorId);
    if (doctor == null) return false;

    doctor.addPatient(patientId);
    return await updateDoctor(doctor);
  }

  @override
  Future<bool> removePatientFromDoctor(
      String doctorId, String patientId) async {
    final doctor = await getDoctorById(doctorId);
    if (doctor == null) return false;

    doctor.removePatient(patientId);
    return await updateDoctor(doctor);
  }

  @override
  Future<bool> addAppointmentToDoctor(
      String doctorId, String appointmentId) async {
    final doctor = await getDoctorById(doctorId);
    if (doctor == null) return false;

    doctor.addAppointment(appointmentId);
    return await updateDoctor(doctor);
  }

  @override
  Future<bool> removeAppointmentFromDoctor(
      String doctorId, String appointmentId) async {
    final doctor = await getDoctorById(doctorId);
    if (doctor == null) return false;

    doctor.removeAppointment(appointmentId);
    return await updateDoctor(doctor);
  }

  @override
  Future<List<String>> getDoctorPatients(String doctorId) async {
    final doctor = await getDoctorById(doctorId);
    return doctor?.patientIds ?? [];
  }

  @override
  Future<List<String>> getDoctorAppointments(String doctorId) async {
    final doctor = await getDoctorById(doctorId);
    return doctor?.appointmentIds ?? [];
  }

  @override
  Future<int> getDoctorCount() async {
    final doctors = await _getDoctors();
    return doctors.length;
  }

  @override
  Future<List<Doctor>> getDoctorsByExperience(int minYears) async {
    final doctors = await _getDoctors();
    return doctors
        .where((doctor) => doctor.yearsOfExperience >= minYears)
        .toList();
  }
}
