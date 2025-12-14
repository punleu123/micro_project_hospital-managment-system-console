import '../models/appointment.dart';
import '../models/enums/appointment_status.dart';
import '../models/enums/appointment_type.dart';
import '../repositories/appointment_repository.dart';

/// Use case for scheduling a new appointment
class ScheduleAppointmentUseCase {
  final AppointmentRepository repository;

  ScheduleAppointmentUseCase(this.repository);

  Future<Result<String>> call({
    required String patientId,
    required String doctorId,
    required DateTime scheduledDateTime,
    required AppointmentType type,
    String? notes,
  }) async {
    try {
      // Validate input
      if (patientId.isEmpty || doctorId.isEmpty) {
        return Result.failure('Patient ID and Doctor ID cannot be empty');
      }

      if (scheduledDateTime.isBefore(DateTime.now())) {
        return Result.failure('Cannot schedule appointment in the past');
      }

      // Check doctor availability
      final isAvailable = await repository.isDoctorAvailable(
        doctorId,
        scheduledDateTime,
      );

      if (!isAvailable) {
        return Result.failure('Doctor is not available at this time');
      }

      // Create appointment
      final appointment = Appointment(
        patientId: patientId,
        doctorId: doctorId,
        scheduledDateTime: scheduledDateTime,
        type: type,
        notes: notes,
      );

      final appointmentId = await repository.createAppointment(appointment);
      return Result.success(appointmentId);
    } catch (e) {
      return Result.failure('Error scheduling appointment: $e');
    }
  }
}

/// Use case for rescheduling an appointment
class RescheduleAppointmentUseCase {
  final AppointmentRepository repository;

  RescheduleAppointmentUseCase(this.repository);

  Future<Result<bool>> call({
    required String appointmentId,
    required DateTime newDateTime,
  }) async {
    try {
      if (newDateTime.isBefore(DateTime.now())) {
        return Result.failure('Cannot reschedule to a past date');
      }

      final appointment = await repository.getAppointmentById(appointmentId);
      if (appointment == null) {
        return Result.failure('Appointment not found');
      }

      if (appointment.status == AppointmentStatus.completed ||
          appointment.status == AppointmentStatus.cancelled) {
        return Result.failure(
            'Cannot reschedule a completed or cancelled appointment');
      }

      // Check if doctor is available at new time
      final isAvailable =
          await repository.isDoctorAvailable(appointment.doctorId, newDateTime);
      if (!isAvailable) {
        return Result.failure('Doctor is not available at the new time');
      }

      appointment.reschedule(newDateTime);
      final success = await repository.updateAppointment(appointment);
      return success
          ? Result.success(true)
          : Result.failure('Failed to update appointment');
    } catch (e) {
      return Result.failure('Error rescheduling appointment: $e');
    }
  }
}

/// Use case for cancelling an appointment
class CancelAppointmentUseCase {
  final AppointmentRepository repository;

  CancelAppointmentUseCase(this.repository);

  Future<Result<bool>> call({
    required String appointmentId,
    required String reason,
  }) async {
    try {
      final appointment = await repository.getAppointmentById(appointmentId);
      if (appointment == null) {
        return Result.failure('Appointment not found');
      }

      if (appointment.status == AppointmentStatus.cancelled) {
        return Result.failure('Appointment is already cancelled');
      }

      if (appointment.status == AppointmentStatus.completed) {
        return Result.failure('Cannot cancel a completed appointment');
      }

      appointment.cancel(reason);
      final success = await repository.updateAppointment(appointment);
      return success
          ? Result.success(true)
          : Result.failure('Failed to cancel appointment');
    } catch (e) {
      return Result.failure('Error cancelling appointment: $e');
    }
  }
}

/// Use case for retrieving appointments
class GetAppointmentsUseCase {
  final AppointmentRepository repository;

  GetAppointmentsUseCase(this.repository);

  Future<Result<List<Appointment>>> getByPatient(String patientId) async {
    try {
      if (patientId.isEmpty) {
        return Result.failure('Patient ID cannot be empty');
      }
      final appointments = await repository.getAppointmentsByPatient(patientId);
      return Result.success(appointments);
    } catch (e) {
      return Result.failure('Error retrieving appointments: $e');
    }
  }

  Future<Result<List<Appointment>>> getByDoctor(String doctorId) async {
    try {
      if (doctorId.isEmpty) {
        return Result.failure('Doctor ID cannot be empty');
      }
      final appointments = await repository.getAppointmentsByDoctor(doctorId);
      return Result.success(appointments);
    } catch (e) {
      return Result.failure('Error retrieving appointments: $e');
    }
  }

  Future<Result<List<Appointment>>> getUpcoming({int daysAhead = 30}) async {
    try {
      final appointments =
          await repository.getUpcomingAppointments(daysAhead: daysAhead);
      return Result.success(appointments);
    } catch (e) {
      return Result.failure('Error retrieving upcoming appointments: $e');
    }
  }
}

/// Generic result wrapper for use case responses
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  Result._({
    required this.data,
    required this.error,
    required this.isSuccess,
  });

  factory Result.success(T data) => Result._(
        data: data,
        error: null,
        isSuccess: true,
      );

  factory Result.failure(String error) => Result._(
        data: null,
        error: error,
        isSuccess: false,
      );
}
