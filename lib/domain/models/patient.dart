import 'package:uuid/uuid.dart';

/// Domain entity representing a hospital patient
class Patient {
  final String id;
  String name;
  String email;
  String phone;
  String medicalHistory;
  final List<String> appointmentIds; // References to appointments
  final DateTime registrationDate;
  DateTime? lastVisitDate;
  bool isActive;

  Patient({
    String? id,
    required this.name,
    required this.email,
    required this.phone,
    required this.medicalHistory,
    List<String>? appointmentIds,
    DateTime? registrationDate,
    this.lastVisitDate,
    this.isActive = true,
  })  : id = id ?? const Uuid().v4(),
        appointmentIds = appointmentIds ?? [],
        registrationDate = registrationDate ?? DateTime.now();

  /// Add appointment reference
  void addAppointment(String appointmentId) {
    if (!appointmentIds.contains(appointmentId)) {
      appointmentIds.add(appointmentId);
    }
  }

  /// Remove appointment reference
  void removeAppointment(String appointmentId) {
    appointmentIds.remove(appointmentId);
  }

  /// Update last visit date
  void updateLastVisit() {
    lastVisitDate = DateTime.now();
  }

  /// Deactivate patient account
  void deactivate() {
    isActive = false;
  }

  /// Activate patient account
  void activate() {
    isActive = true;
  }

  /// Update medical history
  void updateMedicalHistory(String newHistory) {
    medicalHistory = newHistory;
  }

  /// Get number of appointments
  int get appointmentCount => appointmentIds.length;

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'medicalHistory': medicalHistory,
        'appointmentIds': appointmentIds,
        'registrationDate': registrationDate.toIso8601String(),
        'lastVisitDate': lastVisitDate?.toIso8601String(),
        'isActive': isActive,
      };

  /// Create from JSON
  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        medicalHistory: json['medicalHistory'] as String,
        appointmentIds: List<String>.from(json['appointmentIds'] ?? []),
        registrationDate: DateTime.parse(json['registrationDate'] as String),
        lastVisitDate: json['lastVisitDate'] != null
            ? DateTime.parse(json['lastVisitDate'] as String)
            : null,
        isActive: json['isActive'] ?? true,
      );

  @override
  String toString() =>
      'Patient(id: $id, name: $name, email: $email, appointments: ${appointmentIds.length})';
}
