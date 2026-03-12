/// Utility class for date comparisons used across the app.
class DateUtil {
  DateUtil._();

  /// Returns true if the event date string (yyyy-MM-dd) is in the past.
  static bool isPastEvent(String dateStr) {
    try {
      final eventDate = DateTime.parse(dateStr);
      final today = DateTime.now();
      // Compare date-only (ignore time)
      final todayDate = DateTime(today.year, today.month, today.day);
      return eventDate.isBefore(todayDate);
    } catch (_) {
      return false;
    }
  }
}
