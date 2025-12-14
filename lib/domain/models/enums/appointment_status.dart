/// Enumeration of appointment statuses
enum AppointmentStatus {
  scheduled('Scheduled'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled'),
  noShow('No Show');

  final String displayName;
  const AppointmentStatus(this.displayName);
}
