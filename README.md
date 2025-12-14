# Hospital Management System - Console Application

A professional **Hospital Appointment Management System** built with **Clean Architecture** principles in Dart. This console-based application demonstrates industry-standard practices for managing hospital operations including patients, doctors, and appointments.

## 📋 Features

- **Patient Management**: Create and manage patient records with personal information
- **Doctor Management**: Maintain doctor profiles with specialization details
- **Appointment Scheduling**: Book, reschedule, and manage hospital appointments
- **Appointment Types**: Support for different appointment types (Check-up, Surgery, Consultation, Emergency)
- **Status Tracking**: Track appointment statuses (Scheduled, Completed, Cancelled, Rescheduled)
- **Data Persistence**: Local JSON-based data storage for patients, doctors, and appointments
- **Interactive Menu System**: User-friendly console interface for easy navigation

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── data/                          # Data Layer
│   ├── datasources/              # Local data sources (JSON)
│   │   ├── patient_local_datasource.dart
│   │   ├── doctor_local_datasource.dart
│   │   └── appointment_local_datasource.dart
│   ├── repositories/             # Repository implementations
│   │   ├── patient_repository_impl.dart
│   │   ├── doctor_repository_impl.dart
│   │   └── appointment_repository_impl.dart
│   └── json/                     # JSON data files
│       ├── patients.json
│       ├── doctors.json
│       └── appointments.json
│
├── domain/                        # Domain Layer (Business Logic)
│   ├── models/                   # Data models
│   │   ├── patient.dart
│   │   ├── doctor.dart
│   │   ├── appointment.dart
│   │   └── enums/
│   │       ├── appointment_status.dart
│   │       └── appointment_type.dart
│   ├── repositories/             # Repository interfaces
│   │   ├── patient_repository.dart
│   │   ├── doctor_repository.dart
│   │   └── appointment_repository.dart
│   └── usecases/                 # Business logic use cases
│       ├── patient_usecases.dart
│       ├── doctor_usecases.dart
│       └── appointment_usecases.dart
│
└── ui/                            # Presentation Layer
    ├── controllers/              # Controller logic
    │   └── appointment_controller.dart
    ├── menus/                    # Menu interfaces
    │   └── appointment_menu.dart
    └── utils/                    # UI utilities
        └── ui_helper.dart

test/                             # Unit Tests
├── appointment_controller_test.dart
├── appointment_datasource_test.dart
├── appointment_entity_test.dart
└── appointment_usecases_test.dart
```

### Architecture Layers

1. **Presentation Layer (UI)**: Handles user interaction through console menus and controllers
2. **Domain Layer**: Contains business logic, use cases, and repository interfaces
3. **Data Layer**: Implements repositories and manages data sources (JSON files)

## 🚀 Getting Started

### Prerequisites

- [Dart SDK](https://dart.dev/get-dart) (version 3.0.0 or higher)
- A terminal or command prompt

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd micro_project_hospital-managment-system-console
```

2. Get dependencies:
```bash
dart pub get
```

3. Run the application:
```bash
dart run lib/main.dart
```

## 📖 Usage

### Starting the Application

Run the console application to see the interactive menu:

```bash
dart run lib/main.dart
```

### Main Menu Options

- **Patient Management**: Add, view, and manage patient records
- **Doctor Management**: Add, view, and manage doctor profiles
- **Appointment Scheduling**: Create, view, and manage appointments
- **Exit**: Close the application

### Example Workflow

1. **Add a Patient**:
   - Enter patient name
   - Enter age and contact information
   - System assigns a unique patient ID

2. **Add a Doctor**:
   - Enter doctor name
   - Enter specialization
   - System assigns a unique doctor ID

3. **Schedule an Appointment**:
   - Select patient
   - Select doctor
   - Choose appointment type (Check-up, Surgery, etc.)
   - Confirm appointment date/time
   - System confirms and saves the appointment

## 🧪 Testing

The project includes comprehensive unit tests covering:
- Data models and entities
- Use cases and business logic
- Data sources and repositories
- Controllers and business operations

### Running Tests

Run all tests:
```bash
dart test
```

Run specific test file:
```bash
dart test test/appointment_entity_test.dart
```

Run with coverage:
```bash
dart test --coverage=coverage/
```

## 📦 Dependencies

- **uuid** (^4.0.0): For generating unique identifiers
- **test** (^1.25.0): For unit testing framework
- **lints** (^2.1.0): For Dart code linting

## 🏥 Domain Models

### Patient
- ID (UUID)
- Name
- Age
- Contact Information
- Email

### Doctor
- ID (UUID)
- Name
- Specialization
- Contact Information

### Appointment
- ID (UUID)
- Patient ID
- Doctor ID
- Appointment Type (Check-up, Surgery, Consultation, Emergency)
- Status (Scheduled, Completed, Cancelled, Rescheduled)
- Date and Time
- Notes

## 🔐 Data Storage

All data is stored locally in JSON format:
- `lib/data/json/patients.json`: Patient records
- `lib/data/json/doctors.json`: Doctor records
- `lib/data/json/appointments.json`: Appointment records

Data persists between application sessions.

## 📊 Project Structure Documentation

For more detailed information:
- **[PROJECT_FILES.md](PROJECT_FILES.md)**: Detailed file descriptions
- **[USAGE_GUIDE.md](USAGE_GUIDE.md)**: Comprehensive usage instructions
- **[TEST_STRUCTURE.md](TEST_STRUCTURE.md)**: Testing architecture and guidelines
- **[UNIT_TESTING_GUIDE.md](UNIT_TESTING_GUIDE.md)**: Unit test documentation

## 🎯 Design Patterns

- **Repository Pattern**: Abstraction between data and domain layers
- **Use Case Pattern**: Encapsulation of business logic
- **MVC Pattern**: Controller for managing appointment operations
- **Factory Pattern**: Object creation and configuration

## 📝 Code Quality

- Clean Architecture principles
- SOLID principles
- Comprehensive unit tests
- Type-safe Dart code
- Well-documented functions and classes

## 🔄 Workflow

1. **Data Flow**: User Input → UI Controller → Use Cases → Repositories → Data Sources → JSON Files
2. **Separation of Concerns**: Each layer has specific responsibilities
3. **Dependency Injection**: Lower layers are injected into higher layers

## 👥 Contributing

When contributing to this project:
1. Follow the Clean Architecture structure
2. Add corresponding unit tests
3. Ensure all tests pass: `dart test`
4. Maintain code documentation

## 📄 License

This project is part of the Dart/Flutter Year 3 Term 1 Micro-Project series.

## 🤝 Support

For issues or questions:
1. Check the existing documentation files
2. Review the test cases for usage examples
3. Examine the domain models and use cases

---

**Last Updated**: December 2024  
**Version**: 1.0.0  
**Status**: Production Ready ✅
