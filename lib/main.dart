import 'data/datasources/appointment_local_datasource.dart';
import 'data/repositories/appointment_repository_impl.dart';
import 'ui/controllers/appointment_controller.dart';
import 'ui/menus/appointment_menu.dart';
import 'ui/utils/ui_helper.dart';

void main() async {
  try {
    // Initialize appointment system dependencies
    final appointmentDataSource =
        AppointmentLocalDataSource('lib/data/json/appointments.json');
    final appointmentRepository =
        AppointmentRepositoryImpl(appointmentDataSource);
    final appointmentController = AppointmentController(appointmentRepository);
    final appointmentMenu = AppointmentMenu(appointmentController);

    // Start the appointment management system
    await appointmentMenu.showMainMenu();
  } catch (e) {
    UIHelper.printError('Application error: $e');
  }
}
