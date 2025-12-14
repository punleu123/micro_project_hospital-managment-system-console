import '../../domain/models/appointment.dart';
import '../../domain/models/enums/appointment_type.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../domain/usecases/appointment_usecases.dart';

/// Controller that bridges presentation layer with domain/data layers
/// Orchestrates use cases and manages appointment operations
class AppointmentController {
  final AppointmentRepository appointmentRepository;
  late final ScheduleAppointmentUseCase _scheduleAppointmentUseCase;
  late final RescheduleAppointmentUseCase _rescheduleAppointmentUseCase;
  late final CancelAppointmentUseCase _cancelAppointmentUseCase;
  late final GetAppointmentsUseCase _getAppointmentsUseCase;

  AppointmentController(this.appointmentRepository) {
    _scheduleAppointmentUseCase =
        ScheduleAppointmentUseCase(appointmentRepository);
    _rescheduleAppointmentUseCase =
        RescheduleAppointmentUseCase(appointmentRepository);
    _cancelAppointmentUseCase = CancelAppointmentUseCase(appointmentRepository);
    _getAppointmentsUseCase = GetAppointmentsUseCase(appointmentRepository);
  }

  /// Schedule a new appointment
  Future<Result<String>> scheduleAppointment({
    required String patientId,
    required String doctorId,
    required DateTime scheduledDateTime,
    required AppointmentType type,
    String? notes,
  }) async {
    return await _scheduleAppointmentUseCase.call(
      patientId: patientId,
      doctorId: doctorId,
      scheduledDateTime: scheduledDateTime,
      type: type,
      notes: notes,
    );
  }

  /// Reschedule an existing appointment
  Future<Result<bool>> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDateTime,
  }) async {
    return await _rescheduleAppointmentUseCase.call(
      appointmentId: appointmentId,
      newDateTime: newDateTime,
    );
  }

  /// Cancel an appointment
  Future<Result<bool>> cancelAppointment({
    required String appointmentId,
    required String reason,
  }) async {
    return await _cancelAppointmentUseCase.call(
      appointmentId: appointmentId,
      reason: reason,
    );
  }

  /// Get appointments by patient
  Future<Result<List<Appointment>>> getAppointmentsByPatient(
      String patientId) async {
    return await _getAppointmentsUseCase.getByPatient(patientId);
  }

  /// Get appointments by doctor
  Future<Result<List<Appointment>>> getAppointmentsByDoctor(
      String doctorId) async {
    return await _getAppointmentsUseCase.getByDoctor(doctorId);
  }

  /// Get upcoming appointments
  Future<Result<List<Appointment>>> getUpcomingAppointments(
      {int daysAhead = 30}) async {
    return await _getAppointmentsUseCase.getUpcoming(daysAhead: daysAhead);
  }

  /// Get appointment by ID
  Future<Appointment?> getAppointmentById(String appointmentId) async {
    return await appointmentRepository.getAppointmentById(appointmentId);
  }

  /// Check if doctor is available
  Future<bool> isDoctorAvailable(String doctorId, DateTime dateTime) async {
    return await appointmentRepository.isDoctorAvailable(doctorId, dateTime);
  }

  /// Get available slots for doctor
  Future<List<DateTime>> getAvailableSlots(
      String doctorId, DateTime date) async {
    return await appointmentRepository.getAvailableSlots(doctorId, date);
  }
}
