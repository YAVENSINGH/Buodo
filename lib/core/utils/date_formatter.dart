/// Date, time, and duration formatting helpers.
abstract final class DateFormatter {
  static const List<String> monthAbbr = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static const List<String> monthFull = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  /// Format: 10 Oct '26
  static String formatDate(DateTime d) {
    final day = d.day;
    final mon = monthAbbr[d.month - 1];
    final year = d.year.toString().substring(2);
    return "$day $mon '$year";
  }

  /// Format: 9:40 PM / 10:15 AM
  static String formatTime(DateTime d) {
    final hour = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Format duration in seconds to mm:ss (e.g. 0:42, 1:05)
  static String formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
