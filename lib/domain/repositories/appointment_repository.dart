import '../models/appointment.dart';

/// Abstract repository interface for appointment operations
/// Implements repository pattern for data abstraction
abstract class AppointmentRepository {
  /// Create a new appointment
  Future<String> createAppointment(Appointment appointment);

  /// Get appointment by ID
  Future<Appointment?> getAppointmentById(String id);

  /// Get all appointments
  Future<List<Appointment>> getAllAppointments();

  /// Get appointments for a specific patient
  Future<List<Appointment>> getAppointmentsByPatient(String patientId);

  /// Get appointments for a specific doctor
  Future<List<Appointment>> getAppointmentsByDoctor(String doctorId);

  /// Get appointments for a specific date
  Future<List<Appointment>> getAppointmentsByDate(DateTime date);

  /// Get upcoming appointments
  Future<List<Appointment>> getUpcomingAppointments({int daysAhead = 30});

  /// Update an appointment
  Future<bool> updateAppointment(Appointment appointment);

  /// Delete an appointment
  Future<bool> deleteAppointment(String id);

  /// Check doctor availability on a specific date and time
  Future<bool> isDoctorAvailable(String doctorId, DateTime dateTime);

  /// Get available time slots for a doctor on a specific date
  Future<List<DateTime>> getAvailableSlots(String doctorId, DateTime date);
}
