import 'package:test/test.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/appointment.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_status.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_type.dart';

void main() {
  group('Appointment Entity Tests', () {
    late DateTime testDate;

    setUp(() {
      testDate = DateTime.now().add(Duration(days: 1));
    });

    test('Create appointment with auto-generated ID', () {
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.checkUp,
      );

      expect(appointment.id, isNotEmpty);
      expect(appointment.patientId, 'P001');
      expect(appointment.doctorId, 'D001');
      expect(appointment.status, AppointmentStatus.scheduled);
    });

    test('Check appointment is future', () {
      final futureDate = DateTime.now().add(Duration(days: 5));
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: futureDate,
        type: AppointmentType.consultation,
      );

      expect(appointment.isFuture, true);
      expect(appointment.isPast, false);
    });

    test('Check appointment is past', () {
      final pastDate = DateTime.now().subtract(Duration(days: 5));
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: pastDate,
        type: AppointmentType.consultation,
      );

      expect(appointment.isPast, true);
      expect(appointment.isFuture, false);
    });

    test('Start appointment changes status to in progress', () {
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.checkUp,
      );

      appointment.startAppointment();
      expect(appointment.status, AppointmentStatus.inProgress);
    });

    test('Complete appointment changes status to completed', () {
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.checkUp,
      );

      appointment.startAppointment();
      appointment.completeAppointment();
      expect(appointment.status, AppointmentStatus.completed);
    });

    test('Cancel appointment with reason', () {
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.checkUp,
      );

      appointment.cancel('Patient requested cancellation');
      expect(appointment.status, AppointmentStatus.cancelled);
      expect(appointment.cancellationReason, 'Patient requested cancellation');
      expect(appointment.cancelledAt, isNotNull);
    });

    test('Mark appointment as no-show', () {
      final appointment = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.checkUp,
      );

      appointment.markAsNoShow();
      expect(appointment.status, AppointmentStatus.noShow);
    });

    test('JSON serialization and deserialization', () {
      final original = Appointment(
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: testDate,
        type: AppointmentType.consultation,
        notes: 'Test notes',
      );

      final json = original.toJson();
      final restored = Appointment.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.patientId, original.patientId);
      expect(restored.doctorId, original.doctorId);
      expect(restored.type, original.type);
      expect(restored.notes, original.notes);
    });

    test('Appointment type enum values', () {
      expect(AppointmentType.checkUp.displayName, 'Check-up');
      expect(AppointmentType.consultation.displayName, 'Consultation');
      expect(AppointmentType.followUp.displayName, 'Follow-up');
      expect(AppointmentType.surgery.displayName, 'Surgery');
      expect(AppointmentType.emergency.displayName, 'Emergency');
    });

    test('Appointment status enum values', () {
      expect(AppointmentStatus.scheduled.displayName, 'Scheduled');
      expect(AppointmentStatus.inProgress.displayName, 'In Progress');
      expect(AppointmentStatus.completed.displayName, 'Completed');
      expect(AppointmentStatus.cancelled.displayName, 'Cancelled');
      expect(AppointmentStatus.noShow.displayName, 'No Show');
    });
  });
}
