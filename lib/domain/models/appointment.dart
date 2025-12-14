import 'package:uuid/uuid.dart';
import 'enums/appointment_status.dart';
import 'enums/appointment_type.dart';

/// Domain entity representing a hospital appointment
class Appointment {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime scheduledDateTime;
  final AppointmentType type;
  AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;
  DateTime? updatedAt;
  DateTime? cancelledAt;
  String? cancellationReason;

  Appointment({
    String? id,
    required this.patientId,
    required this.doctorId,
    required this.scheduledDateTime,
    required this.type,
    this.status = AppointmentStatus.scheduled,
    this.notes,
    DateTime? createdAt,
    this.updatedAt,
    this.cancelledAt,
    this.cancellationReason,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  /// Check if appointment is in the future
  bool get isFuture => scheduledDateTime.isAfter(DateTime.now());

  /// Check if appointment is in the past
  bool get isPast => scheduledDateTime.isBefore(DateTime.now());

  /// Check if appointment is today
  bool get isToday {
    final now = DateTime.now();
    return scheduledDateTime.year == now.year &&
        scheduledDateTime.month == now.month &&
        scheduledDateTime.day == now.day;
  }

  /// Mark appointment as in progress
  void startAppointment() {
    if (status == AppointmentStatus.scheduled) {
      status = AppointmentStatus.inProgress;
      updatedAt = DateTime.now();
    }
  }

  /// Complete the appointment
  void completeAppointment() {
    if (status == AppointmentStatus.inProgress) {
      status = AppointmentStatus.completed;
      updatedAt = DateTime.now();
    }
  }

  /// Cancel the appointment
  void cancel(String reason) {
    status = AppointmentStatus.cancelled;
    cancellationReason = reason;
    cancelledAt = DateTime.now();
    updatedAt = DateTime.now();
  }

  /// Mark as no-show
  void markAsNoShow() {
    status = AppointmentStatus.noShow;
    updatedAt = DateTime.now();
  }

  /// Reschedule to a new date and time
  void reschedule(DateTime newDateTime) {
    if (status != AppointmentStatus.cancelled &&
        status != AppointmentStatus.completed) {
      final newAppointment = Appointment(
        id: id,
        patientId: patientId,
        doctorId: doctorId,
        scheduledDateTime: newDateTime,
        type: type,
        notes: notes,
        createdAt: createdAt,
      );
      // Copy rescheduled appointment properties
      status = newAppointment.status;
      updatedAt = DateTime.now();
    }
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'doctorId': doctorId,
        'scheduledDateTime': scheduledDateTime.toIso8601String(),
        'type': type.name,
        'status': status.name,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'cancelledAt': cancelledAt?.toIso8601String(),
        'cancellationReason': cancellationReason,
      };

  /// Create from JSON
  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        doctorId: json['doctorId'] as String,
        scheduledDateTime: DateTime.parse(json['scheduledDateTime'] as String),
        type: AppointmentType.values.byName(json['type'] as String),
        status: AppointmentStatus.values.byName(json['status'] as String),
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        cancelledAt: json['cancelledAt'] != null
            ? DateTime.parse(json['cancelledAt'] as String)
            : null,
        cancellationReason: json['cancellationReason'] as String?,
      );

  @override
  String toString() => 'Appointment(id: $id, patient: $patientId, '
      'doctor: $doctorId, scheduled: $scheduledDateTime, '
      'status: ${status.displayName})';
}
