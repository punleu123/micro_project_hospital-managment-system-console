import '../../domain/models/appointment.dart';
import '../../domain/models/enums/appointment_status.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../datasources/appointment_local_datasource.dart';

/// Implementation of AppointmentRepository using local JSON storage
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentLocalDataSource localDataSource;

  // Cache for appointments
  List<Appointment>? _appointmentCache;

  AppointmentRepositoryImpl(this.localDataSource);

  /// Get or load appointments (with caching)
  Future<List<Appointment>> _getAppointments() async {
    _appointmentCache ??= await localDataSource.loadAppointments();
    return _appointmentCache!;
  }

  @override
  Future<String> createAppointment(Appointment appointment) async {
    await localDataSource.addAppointment(appointment);
    _appointmentCache = null; // Invalidate cache
    return appointment.id;
  }

  @override
  Future<Appointment?> getAppointmentById(String id) async {
    final appointments = await _getAppointments();
    try {
      return appointments.firstWhere((apt) => apt.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Appointment>> getAllAppointments() async {
    return await _getAppointments();
  }

  @override
  Future<List<Appointment>> getAppointmentsByPatient(String patientId) async {
    final appointments = await _getAppointments();
    return appointments.where((apt) => apt.patientId == patientId).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDoctor(String doctorId) async {
    final appointments = await _getAppointments();
    return appointments.where((apt) => apt.doctorId == doctorId).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    final appointments = await _getAppointments();
    return appointments.where((apt) {
      return apt.scheduledDateTime.year == date.year &&
          apt.scheduledDateTime.month == date.month &&
          apt.scheduledDateTime.day == date.day;
    }).toList();
  }

  @override
  Future<List<Appointment>> getUpcomingAppointments(
      {int daysAhead = 30}) async {
    final appointments = await _getAppointments();
    final cutoffDate = DateTime.now().add(Duration(days: daysAhead));
    return appointments
        .where((apt) =>
            apt.scheduledDateTime.isAfter(DateTime.now()) &&
            apt.scheduledDateTime.isBefore(cutoffDate) &&
            apt.status == AppointmentStatus.scheduled)
        .toList();
  }

  @override
  Future<bool> updateAppointment(Appointment appointment) async {
    final success = await localDataSource.updateAppointment(appointment);
    if (success) {
      _appointmentCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> deleteAppointment(String id) async {
    final success = await localDataSource.deleteAppointment(id);
    if (success) {
      _appointmentCache = null; // Invalidate cache
    }
    return success;
  }

  @override
  Future<bool> isDoctorAvailable(String doctorId, DateTime dateTime) async {
    final appointments = await _getAppointments();
    final doctorAppointments =
        appointments.where((apt) => apt.doctorId == doctorId).toList();

    for (var apt in doctorAppointments) {
      // Check if appointment is within 1 hour window
      if (apt.status == AppointmentStatus.cancelled) continue;

      final difference =
          apt.scheduledDateTime.difference(dateTime).inMinutes.abs();
      if (difference < 60) {
        return false;
      }
    }
    return true;
  }

  @override
  Future<List<DateTime>> getAvailableSlots(
      String doctorId, DateTime date) async {
    final availableSlots = <DateTime>[];

    // Working hours: 9 AM to 5 PM
    for (int hour = 9; hour < 17; hour++) {
      final slotDateTime = DateTime(date.year, date.month, date.day, hour, 0);

      // Skip if time is in the past
      if (slotDateTime.isBefore(DateTime.now())) {
        continue;
      }

      final isAvailable = await isDoctorAvailable(doctorId, slotDateTime);
      if (isAvailable) {
        availableSlots.add(slotDateTime);
      }
    }

    return availableSlots;
  }
}
