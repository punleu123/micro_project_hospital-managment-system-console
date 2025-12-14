/// Enumeration of appointment types
enum AppointmentType {
  checkUp('Check-up'),
  consultation('Consultation'),
  followUp('Follow-up'),
  surgery('Surgery'),
  emergency('Emergency');

  final String displayName;
  const AppointmentType(this.displayName);
}
