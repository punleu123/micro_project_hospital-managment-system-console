import 'package:test/test.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/appointment.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_status.dart';
import 'package:micro_project_hospital_managment_system_console/domain/models/enums/appointment_type.dart';
import 'package:micro_project_hospital_managment_system_console/data/datasources/appointment_local_datasource.dart';
import 'dart:io';

void main() {
  group('AppointmentLocalDataSource Tests', () {
    late AppointmentLocalDataSource dataSource;
    late File testFile;

    setUp(() {
      testFile = File('test_appointments.json');
      dataSource = AppointmentLocalDataSource(testFile.path);
    });

    tearDown(() {
      if (testFile.existsSync()) {
        testFile.deleteSync();
      }
    });

    test('Load appointments creates sample data on first load', () async {
      final appointments = await dataSource.loadAppointments();
      // Should load 5 sample appointments on first load
      expect(appointments.length, 5);
      expect(appointments[0].id, 'APT001');
    });

    test('Add and load appointment', () async {
      // First load creates sample data (5 appointments)
      await dataSource.loadAppointments();

      final appointment = Appointment(
        id: 'A001',
        patientId: 'P001',
        doctorId: 'D001',
        scheduledDateTime: DateTime.now().add(Duration(days: 1)),
        type: AppointmentType.checkUp,
      );

      await dataSource.addAppointment(appointment);
      final loaded = await dataSource.loadAppointments();

      expect(loaded.length, 6); // 5 sample + 1 new
      expect(loaded.last.id, 'A001');
    });

    test('Update appointment', () async {
      // First load creates sample data
      var appointments = await dataSource.loadAppointments();
      final appointmentToUpdate = appointments[0];

      // Modify the first appointment
      appointmentToUpdate.cancel('Test cancellation');
      await dataSource.updateAppointment(appointmentToUpdate);

      final loaded = await dataSource.loadAppointments();
      expect(loaded[0].status, AppointmentStatus.cancelled);
    });

    test('Delete appointment', () async {
      // First load creates sample data
      var appointments = await dataSource.loadAppointments();
      final initialCount = appointments.length;

      final deleted = await dataSource.deleteAppointment('APT001');

      expect(deleted, true);
      final loaded = await dataSource.loadAppointments();
      expect(loaded.length, initialCount - 1);
    });
  });
}
