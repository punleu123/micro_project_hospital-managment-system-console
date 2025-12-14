import 'dart:io';
import '../../domain/models/appointment.dart';
import '../../domain/models/enums/appointment_type.dart';
import '../controllers/appointment_controller.dart';
import '../utils/ui_helper.dart';

/// Console UI Menu for Appointment Management
class AppointmentMenu {
  final AppointmentController appointmentController;

  AppointmentMenu(this.appointmentController);

  /// Display main appointment menu
  Future<void> showMainMenu() async {
    while (true) {
      UIHelper.clearScreen();
      UIHelper.printHeader('📅 APPOINTMENT MANAGEMENT SYSTEM');
      UIHelper.printBorder();

      print('''
1. Schedule New Appointment
2. View My Appointments (Patient)
3. View Doctor's Appointments
4. View Upcoming Appointments
5. Reschedule Appointment
6. Cancel Appointment
7. Check Doctor Availability
8. View Available Slots
9. Go Back to Main Menu
      ''');

      UIHelper.printBorder();
      stdout.write('Select an option: ');
      final choice = stdin.readLineSync()?.trim() ?? '';

      switch (choice) {
        case '1':
          await _scheduleNewAppointment();
          break;
        case '2':
          await _viewPatientAppointments();
          break;
        case '3':
          await _viewDoctorAppointments();
          break;
        case '4':
          await _viewUpcomingAppointments();
          break;
        case '5':
          await _rescheduleAppointment();
          break;
        case '6':
          await _cancelAppointment();
          break;
        case '7':
          await _checkDoctorAvailability();
          break;
        case '8':
          await _viewAvailableSlots();
          break;
        case '9':
          return;
        default:
          UIHelper.printError('Invalid option. Please try again.');
      }

      UIHelper.pauseExecution();
    }
  }

  /// Schedule a new appointment
  Future<void> _scheduleNewAppointment() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('📝 Schedule New Appointment');
    UIHelper.printBorder();

    try {
      stdout.write('Enter Patient ID: ');
      final patientId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Doctor ID: ');
      final doctorId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Appointment Date (YYYY-MM-DD): ');
      final dateStr = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Appointment Time (HH:MM): ');
      final timeStr = stdin.readLineSync()?.trim() ?? '';

      final dateTime = DateTime.parse('$dateStr ${timeStr}:00');

      print('\nSelect Appointment Type:');
      print('1. Check-up');
      print('2. Consultation');
      print('3. Follow-up');
      print('4. Surgery');
      print('5. Emergency');

      stdout.write('Select type (1-5): ');
      final typeChoice = stdin.readLineSync()?.trim() ?? '';

      final type = _getAppointmentTypeFromChoice(typeChoice);

      stdout.write('Enter Notes (optional): ');
      final notes = stdin.readLineSync()?.trim();

      UIHelper.printLoading('Scheduling appointment...');

      final result = await appointmentController.scheduleAppointment(
        patientId: patientId,
        doctorId: doctorId,
        scheduledDateTime: dateTime,
        type: type,
        notes: notes,
      );

      if (result.isSuccess) {
        UIHelper.printSuccess(
            'Appointment scheduled successfully! ID: ${result.data}');
      } else {
        UIHelper.printError('Failed to schedule appointment: ${result.error}');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// View patient's appointments
  Future<void> _viewPatientAppointments() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('📋 Patient Appointments');
    UIHelper.printBorder();
    print('Available Patients: PAT001, PAT002, PAT003, PAT004, PAT005\n');

    try {
      stdout.write('Enter Patient ID: ');
      final patientId = stdin.readLineSync()?.trim() ?? '';

      UIHelper.printLoading('Fetching appointments...');

      final result =
          await appointmentController.getAppointmentsByPatient(patientId);

      if (result.isSuccess && result.data!.isNotEmpty) {
        _displayAppointmentsList(result.data!);
      } else {
        UIHelper.printInfo('No appointments found for this patient.');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// View doctor's appointments
  Future<void> _viewDoctorAppointments() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('📋 Doctor\'s Appointments');
    UIHelper.printBorder();
    print('Available Doctors: DOC001, DOC002, DOC003, DOC004, DOC005\n');

    try {
      stdout.write('Enter Doctor ID: ');
      final doctorId = stdin.readLineSync()?.trim() ?? '';

      UIHelper.printLoading('Fetching appointments...');

      final result =
          await appointmentController.getAppointmentsByDoctor(doctorId);

      if (result.isSuccess && result.data!.isNotEmpty) {
        _displayAppointmentsList(result.data!);
      } else {
        UIHelper.printInfo('No appointments found for this doctor.');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// View upcoming appointments
  Future<void> _viewUpcomingAppointments() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('📅 Upcoming Appointments');
    UIHelper.printBorder();

    try {
      stdout.write('Show appointments for next (days) [30]: ');
      final input = stdin.readLineSync()?.trim() ?? '30';
      final days = int.tryParse(input) ?? 30;

      UIHelper.printLoading('Fetching upcoming appointments...');

      final result =
          await appointmentController.getUpcomingAppointments(daysAhead: days);

      if (result.isSuccess && result.data!.isNotEmpty) {
        _displayAppointmentsList(result.data!);
      } else {
        UIHelper.printInfo('No upcoming appointments found.');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// Reschedule an appointment
  Future<void> _rescheduleAppointment() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('🔄 Reschedule Appointment');
    UIHelper.printBorder();

    try {
      stdout.write('Enter Appointment ID: ');
      final appointmentId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter New Date (YYYY-MM-DD): ');
      final dateStr = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter New Time (HH:MM): ');
      final timeStr = stdin.readLineSync()?.trim() ?? '';

      final newDateTime = DateTime.parse('$dateStr ${timeStr}:00');

      UIHelper.printLoading('Rescheduling appointment...');

      final result = await appointmentController.rescheduleAppointment(
        appointmentId: appointmentId,
        newDateTime: newDateTime,
      );

      if (result.isSuccess) {
        UIHelper.printSuccess('Appointment rescheduled successfully!');
      } else {
        UIHelper.printError(
            'Failed to reschedule appointment: ${result.error}');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// Cancel an appointment
  Future<void> _cancelAppointment() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('❌ Cancel Appointment');
    UIHelper.printBorder();

    try {
      stdout.write('Enter Appointment ID: ');
      final appointmentId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Cancellation Reason: ');
      final reason = stdin.readLineSync()?.trim() ?? '';

      UIHelper.printLoading('Cancelling appointment...');

      final result = await appointmentController.cancelAppointment(
        appointmentId: appointmentId,
        reason: reason,
      );

      if (result.isSuccess) {
        UIHelper.printSuccess('Appointment cancelled successfully!');
      } else {
        UIHelper.printError('Failed to cancel appointment: ${result.error}');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// Check doctor availability
  Future<void> _checkDoctorAvailability() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('🏥 Check Doctor Availability');
    UIHelper.printBorder();

    try {
      stdout.write('Enter Doctor ID: ');
      final doctorId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Date (YYYY-MM-DD): ');
      final dateStr = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Time (HH:MM): ');
      final timeStr = stdin.readLineSync()?.trim() ?? '';

      final dateTime = DateTime.parse('$dateStr ${timeStr}:00');

      UIHelper.printLoading('Checking availability...');

      final isAvailable =
          await appointmentController.isDoctorAvailable(doctorId, dateTime);

      if (isAvailable) {
        UIHelper.printSuccess(
            'Doctor is available at ${dateTime.toString().split('.')[0]}');
      } else {
        UIHelper.printError(
            'Doctor is not available at ${dateTime.toString().split('.')[0]}');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// View available slots
  Future<void> _viewAvailableSlots() async {
    UIHelper.clearScreen();
    UIHelper.printHeader('⏰ Available Appointment Slots');
    UIHelper.printBorder();

    try {
      stdout.write('Enter Doctor ID: ');
      final doctorId = stdin.readLineSync()?.trim() ?? '';

      stdout.write('Enter Date (YYYY-MM-DD): ');
      final dateStr = stdin.readLineSync()?.trim() ?? '';

      final date = DateTime.parse(dateStr);

      UIHelper.printLoading('Fetching available slots...');

      final slots =
          await appointmentController.getAvailableSlots(doctorId, date);

      if (slots.isNotEmpty) {
        print('\nAvailable Slots:');
        UIHelper.printBorder();
        for (var slot in slots) {
          print('  ${slot.hour.toString().padLeft(2, '0')}:00');
        }
      } else {
        UIHelper.printInfo('No available slots for this date.');
      }
    } catch (e) {
      UIHelper.printError('Error: $e');
    }
  }

  /// Display list of appointments
  void _displayAppointmentsList(List<Appointment> appointments) {
    print('\n');
    UIHelper.printBorder();
    for (var appointment in appointments) {
      final dateTime = appointment.scheduledDateTime;
      final formattedDate =
          '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
      final formattedTime =
          '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

      print('📌 Appointment ID: ${appointment.id}');
      print('   Patient ID: ${appointment.patientId}');
      print('   Doctor ID: ${appointment.doctorId}');
      print('   📅 Date: $formattedDate');
      print('   ⏰ Time: $formattedTime');
      print('   Type: ${appointment.type.displayName}');
      print('   Status: ${appointment.status.displayName}');
      if (appointment.notes != null && appointment.notes!.isNotEmpty) {
        print('   Notes: ${appointment.notes}');
      }
      UIHelper.printBorder();
    }
  }

  /// Get appointment type from user choice
  AppointmentType _getAppointmentTypeFromChoice(String choice) {
    return switch (choice) {
      '1' => AppointmentType.checkUp,
      '2' => AppointmentType.consultation,
      '3' => AppointmentType.followUp,
      '4' => AppointmentType.surgery,
      '5' => AppointmentType.emergency,
      _ => AppointmentType.checkUp,
    };
  }
}
