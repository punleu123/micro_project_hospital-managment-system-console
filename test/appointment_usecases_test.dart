import 'package:test/test.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/appointment.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_status.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_type.dart';
import 'package:micro_project_hospital_managment_system_console/domain/repositories/appointment_repository.dart';
import 'package:micro_project_hospital_managment_system_console/domain/usecases/appointment_usecases.dart';

// Mock repository for testing
class MockAppointmentRepository extends AppointmentRepository {
  final List<Appointment> _appointments = [];

  @override
  Future<String> createAppointment(Appointment appointment) async {
    _appointments.add(appointment);
    return appointment.id;
  }

  @override
  Future<Appointment?> getAppointmentById(String id) async {
    try {
      return _appointments.firstWhere((apt) => apt.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Appointment>> getAllAppointments() async {
    return _appointments;
  }

  @override
  Future<List<Appointment>> getAppointmentsByPatient(String patientId) async {
    return _appointments.where((apt) => apt.patientId == patientId).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDoctor(String doctorId) async {
    return _appointments.where((apt) => apt.doctorId == doctorId).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    return _appointments
        .where((apt) =>
            apt.scheduledDateTime.year == date.year &&
            apt.scheduledDateTime.month == date.month &&
            apt.scheduledDateTime.day == date.day)
        .toList();
  }

  @override
  Future<List<Appointment>> getUpcomingAppointments(
      {int daysAhead = 30}) async {
    final cutoffDate = DateTime.now().add(Duration(days: daysAhead));
    return _appointments
        .where((apt) =>
            apt.scheduledDateTime.isAfter(DateTime.now()) &&
            apt.scheduledDateTime.isBefore(cutoffDate))
        .toList();
  }

  @override
  Future<bool> updateAppointment(Appointment appointment) async {
    final index = _appointments.indexWhere((apt) => apt.id == appointment.id);
    if (index != -1) {
      _appointments[index] = appointment;
      return true;
    }
    return false;
  }

  @override
  Future<bool> deleteAppointment(String id) async {
    final index = _appointments.indexWhere((apt) => apt.id == id);
    if (index != -1) {
      _appointments.removeAt(index);
      return true;
    }
    return false;
  }

  @override
  Future<bool> isDoctorAvailable(String doctorId, DateTime dateTime) async {
    final hasConflict = _appointments.any((apt) =>
        apt.doctorId == doctorId &&
        apt.scheduledDateTime.year == dateTime.year &&
        apt.scheduledDateTime.month == dateTime.month &&
        apt.scheduledDateTime.day == dateTime.day &&
        apt.scheduledDateTime.hour == dateTime.hour);
    return !hasConflict;
  }

  @override
  Future<List<DateTime>> getAvailableSlots(
      String doctorId, DateTime date) async {
    const List<int> businessHours = [9, 10, 11, 13, 14, 15, 16];
    final available = <DateTime>[];

    for (int hour in businessHours) {
      final slotTime = DateTime(date.year, date.month, date.day, hour, 0, 0, 0);
      final isAvailable = await isDoctorAvailable(doctorId, slotTime);
      if (isAvailable) {
        available.add(slotTime);
      }
    }

    return available;
  }
}

void main() {
  group('ScheduleAppointmentUseCase Tests', () {
    late ScheduleAppointmentUseCase useCase;
    late MockAppointmentRepository repository;
    late DateTime futureDate;

    setUp(() {
      repository = MockAppointmentRepository();
      useCase = ScheduleAppointmentUseCase(repository);
      futureDate = DateTime.now().add(Duration(days: 1));
    });

    test('Successfully schedule appointment with valid inputs', () async {
      final result = await useCase.call(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
        notes: 'Regular check-up',
      );

      expect(result.isSuccess, true);
      expect(result.data, isNotEmpty);
      expect(result.error, null);

      final appointment = await repository.getAppointmentById(result.data!);
      expect(appointment?.patientId, 'PAT001');
      expect(appointment?.doctorId, 'DOC001');
      expect(appointment?.type, AppointmentType.checkUp);
    });

    test('Fail when patient ID is empty', () async {
      final result = await useCase.call(
        patientId: '',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Patient ID and Doctor ID cannot be empty');
      expect(result.data, null);
    });

    test('Fail when doctor ID is empty', () async {
      final result = await useCase.call(
        patientId: 'PAT001',
        doctorId: '',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Patient ID and Doctor ID cannot be empty');
    });

    test('Fail when scheduling in the past', () async {
      final pastDate = DateTime.now().subtract(Duration(days: 1));

      final result = await useCase.call(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: pastDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Cannot schedule appointment in the past');
    });

    test('Fail when doctor is not available', () async {
      // First appointment
      await useCase.call(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      // Try to schedule at same time
      final result = await useCase.call(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Doctor is not available at this time');
    });

    test('Successfully schedule with optional notes', () async {
      final result = await useCase.call(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.consultation,
        notes: 'Follow-up for previous surgery',
      );

      expect(result.isSuccess, true);
      final appointment = await repository.getAppointmentById(result.data!);
      expect(appointment?.notes, 'Follow-up for previous surgery');
    });
  });

  group('RescheduleAppointmentUseCase Tests', () {
    late RescheduleAppointmentUseCase useCase;
    late MockAppointmentRepository repository;
    late DateTime futureDate;
    late String appointmentId;

    setUp(() async {
      repository = MockAppointmentRepository();
      useCase = RescheduleAppointmentUseCase(repository);
      futureDate = DateTime.now().add(Duration(days: 1));

      // Create an appointment to reschedule
      final appointment = Appointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );
      appointmentId = appointment.id;
      await repository.createAppointment(appointment);
    });

    test('Successfully reschedule appointment', () async {
      final newDate = DateTime.now().add(Duration(days: 3));

      final result = await useCase.call(
        appointmentId: appointmentId,
        newDateTime: newDate,
      );

      expect(result.isSuccess, true);
      expect(result.data, true);

      final updated = await repository.getAppointmentById(appointmentId);
      expect(updated?.scheduledDateTime.isAfter(DateTime.now()), true);
    });

    test('Fail when rescheduling to past date', () async {
      final pastDate = DateTime.now().subtract(Duration(days: 1));

      final result = await useCase.call(
        appointmentId: appointmentId,
        newDateTime: pastDate,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Cannot reschedule to a past date');
    });

    test('Fail when appointment not found', () async {
      final newDate = DateTime.now().add(Duration(days: 3));

      final result = await useCase.call(
        appointmentId: 'NONEXISTENT',
        newDateTime: newDate,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Appointment not found');
    });

    test('Fail when rescheduling cancelled appointment', () async {
      // Cancel the appointment first
      final apt = await repository.getAppointmentById(appointmentId);
      apt?.cancel('Test cancellation');
      await repository.updateAppointment(apt!);

      final newDate = DateTime.now().add(Duration(days: 3));

      final result = await useCase.call(
        appointmentId: appointmentId,
        newDateTime: newDate,
      );

      expect(result.isSuccess, false);
      expect(result.error,
          'Cannot reschedule a completed or cancelled appointment');
    });

    test('Fail when rescheduling completed appointment', () async {
      // Complete the appointment first
      final apt = await repository.getAppointmentById(appointmentId);
      apt?.startAppointment();
      apt?.completeAppointment();
      await repository.updateAppointment(apt!);

      final newDate = DateTime.now().add(Duration(days: 3));

      final result = await useCase.call(
        appointmentId: appointmentId,
        newDateTime: newDate,
      );

      expect(result.isSuccess, false);
      expect(result.error,
          'Cannot reschedule a completed or cancelled appointment');
    });

    test('Fail when doctor not available at new time', () async {
      // Create another appointment at the new time
      final newDate = DateTime.now().add(Duration(days: 3));
      final conflictingApt = Appointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: newDate,
        type: AppointmentType.checkUp,
      );
      await repository.createAppointment(conflictingApt);

      // Try to reschedule to the same time
      final result = await useCase.call(
        appointmentId: appointmentId,
        newDateTime: newDate,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Doctor is not available at the new time');
    });
  });

  group('CancelAppointmentUseCase Tests', () {
    late CancelAppointmentUseCase useCase;
    late MockAppointmentRepository repository;
    late DateTime futureDate;
    late String appointmentId;

    setUp(() async {
      repository = MockAppointmentRepository();
      useCase = CancelAppointmentUseCase(repository);
      futureDate = DateTime.now().add(Duration(days: 1));

      final appointment = Appointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );
      appointmentId = appointment.id;
      await repository.createAppointment(appointment);
    });

    test('Successfully cancel appointment', () async {
      final result = await useCase.call(
        appointmentId: appointmentId,
        reason: 'Patient requested cancellation',
      );

      expect(result.isSuccess, true);
      expect(result.data, true);

      final cancelled = await repository.getAppointmentById(appointmentId);
      expect(cancelled?.status, AppointmentStatus.cancelled);
      expect(cancelled?.cancellationReason, 'Patient requested cancellation');
    });

    test('Fail when appointment not found', () async {
      final result = await useCase.call(
        appointmentId: 'NONEXISTENT',
        reason: 'Patient requested cancellation',
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Appointment not found');
    });

    test('Fail when cancelling already cancelled appointment', () async {
      // Cancel first time
      await useCase.call(
        appointmentId: appointmentId,
        reason: 'Patient requested',
      );

      // Try to cancel again
      final result = await useCase.call(
        appointmentId: appointmentId,
        reason: 'Another reason',
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Appointment is already cancelled');
    });

    test('Fail when cancelling completed appointment', () async {
      // Complete the appointment
      final apt = await repository.getAppointmentById(appointmentId);
      apt?.startAppointment();
      apt?.completeAppointment();
      await repository.updateAppointment(apt!);

      final result = await useCase.call(
        appointmentId: appointmentId,
        reason: 'Appointment already completed',
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Cannot cancel a completed appointment');
    });

    test('Records cancellation timestamp', () async {
      await useCase.call(
        appointmentId: appointmentId,
        reason: 'Test cancellation',
      );

      final cancelled = await repository.getAppointmentById(appointmentId);

      expect(cancelled?.cancelledAt, isNotNull);
      expect(cancelled?.status, AppointmentStatus.cancelled);
      expect(cancelled?.cancellationReason, 'Test cancellation');
    });
  });

  group('GetAppointmentsUseCase Tests', () {
    late GetAppointmentsUseCase useCase;
    late MockAppointmentRepository repository;
    late DateTime futureDate;

    setUp(() async {
      repository = MockAppointmentRepository();
      useCase = GetAppointmentsUseCase(repository);
      futureDate = DateTime.now().add(Duration(days: 1));

      // Create sample appointments
      final apt1 = Appointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      final apt2 = Appointment(
        patientId: 'PAT001',
        doctorId: 'DOC002',
        scheduledDateTime: futureDate.add(Duration(days: 1)),
        type: AppointmentType.followUp,
      );

      final apt3 = Appointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate.add(Duration(days: 2)),
        type: AppointmentType.consultation,
      );

      await repository.createAppointment(apt1);
      await repository.createAppointment(apt2);
      await repository.createAppointment(apt3);
    });

    test('Get appointments by patient', () async {
      final result = await useCase.getByPatient('PAT001');

      expect(result.isSuccess, true);
      expect(result.data?.length, 2);
      expect(
        result.data?.every((apt) => apt.patientId == 'PAT001'),
        true,
      );
    });

    test('Fail getting appointments with empty patient ID', () async {
      final result = await useCase.getByPatient('');

      expect(result.isSuccess, false);
      expect(result.error, 'Patient ID cannot be empty');
    });

    test('Return empty list for patient with no appointments', () async {
      final result = await useCase.getByPatient('PAT999');

      expect(result.isSuccess, true);
      expect(result.data?.length, 0);
    });

    test('Get appointments by doctor', () async {
      final result = await useCase.getByDoctor('DOC001');

      expect(result.isSuccess, true);
      expect(result.data?.length, 2);
      expect(
        result.data?.every((apt) => apt.doctorId == 'DOC001'),
        true,
      );
    });

    test('Fail getting appointments with empty doctor ID', () async {
      final result = await useCase.getByDoctor('');

      expect(result.isSuccess, false);
      expect(result.error, 'Doctor ID cannot be empty');
    });

    test('Get upcoming appointments', () async {
      final result = await useCase.getUpcoming(daysAhead: 30);

      expect(result.isSuccess, true);
      expect(result.data?.length, greaterThanOrEqualTo(2));
      expect(
        result.data
            ?.every((apt) => apt.scheduledDateTime.isAfter(DateTime.now())),
        true,
      );
    });

    test('Get upcoming appointments with default 30 days', () async {
      final result = await useCase.getUpcoming();

      expect(result.isSuccess, true);
      expect(result.data?.length, 3);
    });
  });

  group('Result Wrapper Tests', () {
    test('Success result contains data', () {
      final result = Result.success('Test Data');

      expect(result.isSuccess, true);
      expect(result.data, 'Test Data');
      expect(result.error, null);
    });

    test('Failure result contains error message', () {
      final result = Result<String>.failure('Test Error');

      expect(result.isSuccess, false);
      expect(result.data, null);
      expect(result.error, 'Test Error');
    });

    test('Success result with complex data type', () {
      final testData = [1, 2, 3, 4, 5];
      final result = Result.success(testData);

      expect(result.isSuccess, true);
      expect(result.data, testData);
    });

    test('Failure result without data', () {
      final result = Result<List<int>>.failure('Something went wrong');

      expect(result.isSuccess, false);
      expect(result.error, 'Something went wrong');
      expect(result.data, null);
    });
  });
}
