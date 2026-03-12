/// Application-wide constants used across the Campus Events Manager app.
/// Centralizes magic numbers and configuration values for maintainability.
class Constants {
  Constants._(); // Prevent instantiation

  // ============================================================
  // Event Categories — used for filtering on the Event List screen
  // ============================================================
  static const List<String> eventCategories = [
    'All', 'Academic', 'Sports', 'Cultural', 'Workshop', 'Social', 'Career',
  ];

  // ============================================================
  // Input Validation Limits
  // ============================================================
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
  static const int maxFeedbackLength = 500;
  static const int minFeedbackLength = 10;
  static const int maxSearchLength = 100;

  // ============================================================
  // Star Rating Range
  // ============================================================
  static const int minRating = 1;
  static const int maxRating = 5;

  // ============================================================
  // Network Configuration
  // ============================================================
  static const int networkTimeoutMs = 10000;
  static const int simulatedNetworkDelayMs = 800;

  // ============================================================
  // Date used for determining past events (current mock date)
  // ============================================================
  static const String currentDate = '2026-03-02';
}
