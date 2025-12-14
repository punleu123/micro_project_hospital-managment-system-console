import 'package:uuid/uuid.dart';

/// Domain entity representing a hospital doctor
class Doctor {
  final String id;
  String name;
  String email;
  String phone;
  String specialization;
  String licenseNumber;
  int yearsOfExperience;
  final List<String> appointmentIds; // References to appointments
  final List<String> patientIds; // References to patients treated
  String department;
  final DateTime hireDate;
  bool isAvailable;
  bool isActive;

  Doctor({
    String? id,
    required this.name,
    required this.email,
    required this.phone,
    required this.specialization,
    required this.licenseNumber,
    required this.yearsOfExperience,
    List<String>? appointmentIds,
    List<String>? patientIds,
    required this.department,
    DateTime? hireDate,
    this.isAvailable = true,
    this.isActive = true,
  })  : id = id ?? const Uuid().v4(),
        appointmentIds = appointmentIds ?? [],
        patientIds = patientIds ?? [],
        hireDate = hireDate ?? DateTime.now();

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

  /// Add patient reference
  void addPatient(String patientId) {
    if (!patientIds.contains(patientId)) {
      patientIds.add(patientId);
    }
  }

  /// Remove patient reference
  void removePatient(String patientId) {
    patientIds.remove(patientId);
  }

  /// Set availability status
  void setAvailability(bool available) {
    isAvailable = available;
  }

  /// Deactivate doctor account
  void deactivate() {
    isActive = false;
  }

  /// Activate doctor account
  void activate() {
    isActive = true;
  }

  /// Update specialization
  void updateSpecialization(String newSpecialization) {
    specialization = newSpecialization;
  }

  /// Update department
  void updateDepartment(String newDepartment) {
    department = newDepartment;
  }

  /// Get number of appointments
  int get appointmentCount => appointmentIds.length;

  /// Get number of patients treated
  int get patientCount => patientIds.length;

  /// Get years of experience
  int get experience => yearsOfExperience;

  /// Add experience (for anniversary/milestones)
  void addExperience(int years) {
    yearsOfExperience += years;
  }

  /// Get professional title
  String get professionalTitle => 'Dr. $name ($specialization)';

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'specialization': specialization,
        'licenseNumber': licenseNumber,
        'yearsOfExperience': yearsOfExperience,
        'appointmentIds': appointmentIds,
        'patientIds': patientIds,
        'department': department,
        'hireDate': hireDate.toIso8601String(),
        'isAvailable': isAvailable,
        'isActive': isActive,
      };

  /// Create from JSON
  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        specialization: json['specialization'] as String,
        licenseNumber: json['licenseNumber'] as String,
        yearsOfExperience: json['yearsOfExperience'] as int,
        appointmentIds: List<String>.from(json['appointmentIds'] ?? []),
        patientIds: List<String>.from(json['patientIds'] ?? []),
        department: json['department'] as String,
        hireDate: DateTime.parse(json['hireDate'] as String),
        isAvailable: json['isAvailable'] ?? true,
        isActive: json['isActive'] ?? true,
      );

  @override
  String toString() =>
      'Doctor(id: $id, name: $name, specialization: $specialization, patients: ${patientIds.length}, appointments: ${appointmentIds.length})';
}
