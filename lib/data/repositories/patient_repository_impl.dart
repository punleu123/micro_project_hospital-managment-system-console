import '../../domain/models/patient.dart';
import '../../domain/repositories/patient_repository.dart';
import '../datasources/patient_local_datasource.dart';

/// Implementation of PatientRepository using local JSON storage
class PatientRepositoryImpl implements PatientRepository {
  final PatientLocalDataSource localDataSource;

  // Cache for patients
  List<Patient>? _patientCache;

  PatientRepositoryImpl(this.localDataSource);

  /// Get or load patients (with caching)
  Future<List<Patient>> _getPatients() async {
    _patientCache ??= await localDataSource.loadPatients();
    return _patientCache!;
  }

  @override
  Future<String> createPatient(Patient patient) async {
    await localDataSource.addPatient(patient);
    _patientCache = null; // Invalidate cache
    return patient.id;
  }

  @override
  Future<Patient?> getPatientById(String id) async {
    final patients = await _getPatients();
    try {
      return patients.firstWhere((patient) => patient.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Patient>> getAllPatients() async {
    return await _getPatients();
  }

  @override
  Future<List<Patient>> getActivePatients() async {
    final patients = await _getPatients();
    return patients.where((patient) => patient.isActive).toList();
  }

  @override
  Future<List<Patient>> searchPatientsByName(String name) async {
    final patients = await _getPatients();
    return patients
        .where((patient) =>
            patient.name.toLowerCase().contains(name.toLowerCase()))
        .toList();
  }

  @override
  Future<Patient?> getPatientByEmail(String email) async {
    final patients = await _getPatients();
    try {
      return patients.firstWhere((patient) => patient.email == email);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updatePatient(Patient patient) async {
    final success = await localDataSource.updatePatient(patient);
    if (success) {
      _patientCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> deletePatient(String id) async {
    final success = await localDataSource.deletePatient(id);
    if (success) {
      _patientCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> addAppointmentToPatient(
      String patientId, String appointmentId) async {
    final patient = await getPatientById(patientId);
    if (patient == null) return false;

    patient.addAppointment(appointmentId);
    return await updatePatient(patient);
  }

  @override
  Future<bool> removeAppointmentFromPatient(
      String patientId, String appointmentId) async {
    final patient = await getPatientById(patientId);
    if (patient == null) return false;

    patient.removeAppointment(appointmentId);
    return await updatePatient(patient);
  }

  @override
  Future<List<String>> getPatientAppointments(String patientId) async {
    final patient = await getPatientById(patientId);
    return patient?.appointmentIds ?? [];
  }

  @override
  Future<int> getPatientCount() async {
    final patients = await _getPatients();
    return patients.length;
  }
}
