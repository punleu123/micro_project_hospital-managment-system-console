import 'dart:io';

/// Helper class for console UI utilities
class UIHelper {
  static final String _border = '═' * 60;
  static final String _divider = '─' * 60;

  /// Clear console screen
  static void clearScreen() {
    if (Platform.isWindows) {
      Process.runSync('cmd', ['/c', 'cls']);
    } else {
      Process.runSync('clear', []);
    }
  }

  /// Print a header with styling
  static void printHeader(String text) {
    print('\n┌$_border┐');
    print('│ $text'.padRight(61) + '│');
    print('└$_border┘\n');
  }

  /// Print a border line
  static void printBorder() {
    print('├$_divider┤');
  }

  /// Print success message
  static void printSuccess(String message) {
    print('\n✅ SUCCESS: $message\n');
  }

  /// Print error message
  static void printError(String message) {
    print('\n❌ ERROR: $message\n');
  }

  /// Print info message
  static void printInfo(String message) {
    print('\nℹ️  INFO: $message\n');
  }

  /// Print loading message
  static void printLoading(String message) {
    print('\n⏳ $message');
  }

  /// Pause execution
  static void pauseExecution() {
    print('\nPress Enter to continue...');
    stdin.readLineSync();
  }

  /// Format date and time
  static String formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}'
        '-${dateTime.day.toString().padLeft(2, '0')} '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// Format date only
  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}'
        '-${date.day.toString().padLeft(2, '0')}';
  }

  /// Create a table row
  static void printTableRow(List<String> columns, {List<int>? widths}) {
    final columnWidths = widths ?? List.filled(columns.length, 20);
    final row = columns
        .asMap()
        .entries
        .map((e) => e.value.padRight(columnWidths[e.key]))
        .join(' │ ');
    print('│ $row │');
  }

  /// Print table header
  static void printTableHeader(List<String> columns, {List<int>? widths}) {
    final columnWidths = widths ?? List.filled(columns.length, 20);
    final totalWidth =
        columnWidths.fold<int>(0, (a, b) => a + b) + (columns.length * 3);
    print('┌${'─' * totalWidth}┐');
    printTableRow(columns, widths: widths);
    print('├${'─' * totalWidth}┤');
  }

  /// Print table footer
  static void printTableFooter(List<String> columns, {List<int>? widths}) {
    final columnWidths = widths ?? List.filled(columns.length, 20);
    final totalWidth =
        columnWidths.fold<int>(0, (a, b) => a + b) + (columns.length * 3);
    print('└${'─' * totalWidth}┘');
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  /// Validate phone format
  static bool isValidPhone(String phone) {
    return RegExp(r'^\d{10,}$').hasMatch(phone.replaceAll(RegExp(r'\D'), ''));
  }

  /// Validate ID format
  static bool isValidId(String id) {
    return id.isNotEmpty && id.length > 0;
  }
}
