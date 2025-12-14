import 'package:test/test.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/appointment.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_status.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_type.dart';
import 'package:micro_project_hospital_managment_system_console/domain/repositories/appointment_repository.dart';
import 'package:micro_project_hospital_managment_system_console/ui/controllers/appointment_controller.dart';

// Mock repository for controller testing
class MockRepositoryForController extends AppointmentRepository {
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
  group('AppointmentController Tests', () {
    late AppointmentController controller;
    late MockRepositoryForController repository;
    late DateTime futureDate;

    setUp(() {
      repository = MockRepositoryForController();
      controller = AppointmentController(repository);
      futureDate = DateTime.now().add(Duration(days: 1));
    });

    test('Controller initialization', () {
      expect(controller.appointmentRepository, isNotNull);
    });

    test('Schedule appointment through controller', () async {
      final result = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
        notes: 'Regular check-up',
      );

      expect(result.isSuccess, true);
      expect(result.data, isNotEmpty);
    });

    test('Reschedule appointment through controller', () async {
      // First schedule
      final scheduleResult = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      // Then reschedule
      final newDate = DateTime.now().add(Duration(days: 3));
      final rescheduleResult = await controller.rescheduleAppointment(
        appointmentId: scheduleResult.data!,
        newDateTime: newDate,
      );

      expect(rescheduleResult.isSuccess, true);
    });

    test('Cancel appointment through controller', () async {
      // First schedule
      final scheduleResult = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      // Then cancel
      final cancelResult = await controller.cancelAppointment(
        appointmentId: scheduleResult.data!,
        reason: 'Patient requested',
      );

      expect(cancelResult.isSuccess, true);
    });

    test('Get appointments by patient through controller', () async {
      // Schedule two appointments
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC002',
        scheduledDateTime: futureDate.add(Duration(days: 1)),
        type: AppointmentType.consultation,
      );

      final result = await controller.getAppointmentsByPatient('PAT001');

      expect(result.isSuccess, true);
      expect(result.data?.length, 2);
    });

    test('Get appointments by doctor through controller', () async {
      // Schedule appointments for same doctor
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      await controller.scheduleAppointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate.add(Duration(days: 1)),
        type: AppointmentType.followUp,
      );

      final result = await controller.getAppointmentsByDoctor('DOC001');

      expect(result.isSuccess, true);
      expect(result.data?.length, 2);
    });

    test('Get upcoming appointments through controller', () async {
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      final result = await controller.getUpcomingAppointments();

      expect(result.isSuccess, true);
      expect(result.data?.length, 1);
    });

    test('Get appointment by ID through controller', () async {
      final scheduleResult = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      final appointment =
          await controller.getAppointmentById(scheduleResult.data!);

      expect(appointment, isNotNull);
      expect(appointment?.patientId, 'PAT001');
      expect(appointment?.doctorId, 'DOC001');
    });

    test('Check doctor availability through controller', () async {
      // Schedule appointment
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      // Check availability at scheduled time
      final isAvailable =
          await controller.isDoctorAvailable('DOC001', futureDate);

      expect(isAvailable, false); // Not available at scheduled time
    });

    test('Get available slots through controller', () async {
      final slots = await controller.getAvailableSlots(
        'DOC001',
        DateTime.now().add(Duration(days: 1)),
      );

      expect(slots, isNotEmpty);
      expect(slots.length, greaterThan(0));
    });

    test('Handle concurrent scheduling', () async {
      final date1 = DateTime.now().add(Duration(days: 1));
      final date2 = DateTime.now().add(Duration(days: 1, hours: 2));

      final result1 = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: date1,
        type: AppointmentType.checkUp,
      );

      final result2 = await controller.scheduleAppointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: date2,
        type: AppointmentType.consultation,
      );

      expect(result1.isSuccess, true);
      expect(result2.isSuccess, true);
      expect(result1.data != result2.data, true);
    });

    test('Prevent double-booking through controller', () async {
      // First appointment
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      // Try to book same doctor at same time
      final result = await controller.scheduleAppointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: futureDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, 'Doctor is not available at this time');
    });
  });

  group('AppointmentController Error Handling', () {
    late AppointmentController controller;
    late MockRepositoryForController repository;

    setUp(() {
      repository = MockRepositoryForController();
      controller = AppointmentController(repository);
    });

    test('Handle scheduling in past gracefully', () async {
      final pastDate = DateTime.now().subtract(Duration(days: 1));

      final result = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: pastDate,
        type: AppointmentType.checkUp,
      );

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
    });

    test('Handle rescheduling nonexistent appointment', () async {
      final newDate = DateTime.now().add(Duration(days: 3));

      final result = await controller.rescheduleAppointment(
        appointmentId: 'NONEXISTENT',
        newDateTime: newDate,
      );

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
    });

    test('Handle cancelling nonexistent appointment', () async {
      final result = await controller.cancelAppointment(
        appointmentId: 'NONEXISTENT',
        reason: 'Test',
      );

      expect(result.isSuccess, false);
      expect(result.error, isNotNull);
    });

    test('Handle querying nonexistent patient', () async {
      final result =
          await controller.getAppointmentsByPatient('NONEXISTENT_PATIENT');

      expect(result.isSuccess, true);
      expect(result.data?.length, 0);
    });

    test('Handle querying nonexistent doctor', () async {
      final result =
          await controller.getAppointmentsByDoctor('NONEXISTENT_DOCTOR');

      expect(result.isSuccess, true);
      expect(result.data?.length, 0);
    });
  });

  group('AppointmentController Business Logic Integration', () {
    late AppointmentController controller;
    late MockRepositoryForController repository;

    setUp(() {
      repository = MockRepositoryForController();
      controller = AppointmentController(repository);
    });

    test('Complete appointment workflow: Schedule -> Reschedule -> Cancel',
        () async {
      final initialDate = DateTime.now().add(Duration(days: 1));

      // Step 1: Schedule
      final scheduleResult = await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: initialDate,
        type: AppointmentType.checkUp,
        notes: 'Initial check-up',
      );

      expect(scheduleResult.isSuccess, true);
      final appointmentId = scheduleResult.data!;

      // Step 2: Verify appointment exists
      final apt = await controller.getAppointmentById(appointmentId);
      expect(apt?.status, AppointmentStatus.scheduled);

      // Step 3: Reschedule
      final rescheduleDate = DateTime.now().add(Duration(days: 5));
      final rescheduleResult = await controller.rescheduleAppointment(
        appointmentId: appointmentId,
        newDateTime: rescheduleDate,
      );

      expect(rescheduleResult.isSuccess, true);

      // Step 4: Cancel
      final cancelResult = await controller.cancelAppointment(
        appointmentId: appointmentId,
        reason: 'Patient requested due to schedule conflict',
      );

      expect(cancelResult.isSuccess, true);

      // Step 5: Verify cancellation
      final cancelledApt = await controller.getAppointmentById(appointmentId);
      expect(cancelledApt?.status, AppointmentStatus.cancelled);
      expect(cancelledApt?.cancellationReason, isNotNull);
    });
    test('Multiple patients with multiple doctors', () async {
      final date1 = DateTime.now().add(Duration(days: 1));
      final date2 = DateTime.now().add(Duration(days: 2));

      // Patient 1 with Doctor 1
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC001',
        scheduledDateTime: date1,
        type: AppointmentType.checkUp,
      );

      // Patient 1 with Doctor 2
      await controller.scheduleAppointment(
        patientId: 'PAT001',
        doctorId: 'DOC002',
        scheduledDateTime: date1.add(Duration(hours: 2)),
        type: AppointmentType.consultation,
      );

      // Patient 2 with Doctor 1
      await controller.scheduleAppointment(
        patientId: 'PAT002',
        doctorId: 'DOC001',
        scheduledDateTime: date2,
        type: AppointmentType.followUp,
      );

      // Verify patient 1 has 2 appointments
      final pat1Apts = await controller.getAppointmentsByPatient('PAT001');
      expect(pat1Apts.data?.length, 2);

      // Verify doctor 1 has 2 appointments
      final doc1Apts = await controller.getAppointmentsByDoctor('DOC001');
      expect(doc1Apts.data?.length, 2);

      // Verify patient 2 has 1 appointment
      final pat2Apts = await controller.getAppointmentsByPatient('PAT002');
      expect(pat2Apts.data?.length, 1);
    });
  });
}
