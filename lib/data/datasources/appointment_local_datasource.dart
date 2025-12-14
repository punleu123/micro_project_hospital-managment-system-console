import 'dart:convert';
import 'dart:io';
import '../../domain/models/appointment.dart';

/// Local data source for appointments using JSON file storage
class AppointmentLocalDataSource {
  final String filePath;

  AppointmentLocalDataSource(this.filePath);

  /// Load all appointments from JSON file
  Future<List<Appointment>> loadAppointments() async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        // Create default sample data if file doesn't exist
        await _createSampleData(file);
      }

      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      final appointmentsList = json['appointments'] as List<dynamic>? ?? [];

      return appointmentsList
          .map((item) => Appointment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error loading appointments: $e');
    }
  }

  /// Create sample data file
  Future<void> _createSampleData(File file) async {
    try {
      final sampleData = {
        'appointments': [
          {
            'id': 'APT001',
            'patientId': 'PAT001',
            'doctorId': 'DOC001',
            'scheduledDateTime': '2025-12-20T09:00:00.000Z',
            'type': 'checkUp',
            'status': 'scheduled',
            'notes': 'Regular health checkup',
            'createdAt': '2025-12-14T08:00:00.000Z',
          },
          {
            'id': 'APT002',
            'patientId': 'PAT002',
            'doctorId': 'DOC002',
            'scheduledDateTime': '2025-12-18T10:30:00.000Z',
            'type': 'consultation',
            'status': 'scheduled',
            'notes': 'Consultation for headaches',
            'createdAt': '2025-12-14T08:15:00.000Z',
          },
          {
            'id': 'APT003',
            'patientId': 'PAT003',
            'doctorId': 'DOC003',
            'scheduledDateTime': '2025-12-21T14:00:00.000Z',
            'type': 'followUp',
            'status': 'scheduled',
            'notes': 'Follow-up after surgery',
            'createdAt': '2025-12-14T08:30:00.000Z',
          },
          {
            'id': 'APT004',
            'patientId': 'PAT001',
            'doctorId': 'DOC002',
            'scheduledDateTime': '2025-12-22T11:00:00.000Z',
            'type': 'checkUp',
            'status': 'scheduled',
            'notes': 'Blood pressure monitoring',
            'createdAt': '2025-12-14T09:00:00.000Z',
          },
          {
            'id': 'APT005',
            'patientId': 'PAT002',
            'doctorId': 'DOC001',
            'scheduledDateTime': '2025-12-19T15:30:00.000Z',
            'type': 'consultation',
            'status': 'scheduled',
            'notes': 'Dental consultation',
            'createdAt': '2025-12-14T09:15:00.000Z',
          },
        ],
      };
      await file.writeAsString(jsonEncode(sampleData));
    } catch (e) {
      throw Exception('Error creating sample data: $e');
    }
  }

  /// Save appointments to JSON file
  Future<void> saveAppointments(List<Appointment> appointments) async {
    try {
      final file = File(filePath);
      final jsonData = {
        'appointments': appointments.map((a) => a.toJson()).toList(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      await file.writeAsString(jsonEncode(jsonData));
    } catch (e) {
      throw Exception('Error saving appointments: $e');
    }
  }

  /// Add a single appointment
  Future<void> addAppointment(Appointment appointment) async {
    try {
      final appointments = await loadAppointments();
      appointments.add(appointment);
      await saveAppointments(appointments);
    } catch (e) {
      throw Exception('Error adding appointment: $e');
    }
  }

  /// Update a single appointment
  Future<bool> updateAppointment(Appointment appointment) async {
    try {
      final appointments = await loadAppointments();
      final index = appointments.indexWhere((a) => a.id == appointment.id);
      if (index == -1) return false;

      appointments[index] = appointment;
      await saveAppointments(appointments);
      return true;
    } catch (e) {
      throw Exception('Error updating appointment: $e');
    }
  }

  /// Delete an appointment
  Future<bool> deleteAppointment(String id) async {
    try {
      final appointments = await loadAppointments();
      final initialLength = appointments.length;
      appointments.removeWhere((a) => a.id == id);

      if (appointments.length < initialLength) {
        await saveAppointments(appointments);
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Error deleting appointment: $e');
    }
  }
}
