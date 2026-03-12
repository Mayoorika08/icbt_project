import '../config/constants.dart';

/// Utility class providing input validation for all forms across the app.
/// Each method returns null if valid, or an error message string if invalid.
/// Used by TextFormField validators for inline error display.
class ValidationUtil {
  ValidationUtil._(); // Prevent instantiation

  /// Validates an email address format using a standard regex pattern.
  /// Checks for: non-empty, contains @, valid domain with TLD.
  static String? validateEmail(String email) {
    final emailRegex =
        RegExp(r'^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
    if (email.trim().isEmpty) return 'Email is required';
    if (!emailRegex.hasMatch(email)) return 'Please enter a valid email address';
    return null;
  }

  /// Validates password meets minimum and maximum length requirements.
  static String? validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < Constants.minPasswordLength) {
      return 'Password must be at least ${Constants.minPasswordLength} characters';
    }
    if (password.length > Constants.maxPasswordLength) {
      return 'Password must be less than ${Constants.maxPasswordLength} characters';
    }
    return null;
  }

  /// Validates a user's display name (required, min/max length).
  static String? validateName(String name) {
    if (name.trim().isEmpty) return 'Name is required';
    if (name.length < Constants.minNameLength) {
      return 'Name must be at least ${Constants.minNameLength} characters';
    }
    if (name.length > Constants.maxNameLength) {
      return 'Name must be less than ${Constants.maxNameLength} characters';
    }
    return null;
  }

  /// Validates a university student ID (required, minimum 3 characters).
  static String? validateStudentId(String studentId) {
    if (studentId.trim().isEmpty) return 'Student ID is required';
    if (studentId.length < 3) return 'Please enter a valid Student ID';
    return null;
  }

  /// Validates feedback comment text (required, min/max length).
  static String? validateFeedbackComment(String comment) {
    if (comment.trim().isEmpty) return 'Please write a comment';
    if (comment.length < Constants.minFeedbackLength) {
      return 'Comment must be at least ${Constants.minFeedbackLength} characters';
    }
    if (comment.length > Constants.maxFeedbackLength) {
      return 'Comment must be less than ${Constants.maxFeedbackLength} characters';
    }
    return null;
  }

  /// Validates a star rating value is within the allowed range (1-5).
  static String? validateRating(int rating) {
    if (rating < Constants.minRating) return 'Please select a rating';
    if (rating > Constants.maxRating) return 'Invalid rating value';
    return null;
  }

  /// Validates that the confirm password matches the original password.
  static String? validateConfirmPassword(String password, String confirm) {
    if (confirm.isEmpty) return 'Please confirm your password';
    if (password != confirm) return 'Passwords do not match';
    return null;
  }

  // ============================================================
  // Event Creation Validators
  // ============================================================

  /// Validates event title (required, min 3, max 100 characters).
  static String? validateEventTitle(String title) {
    if (title.trim().isEmpty) return 'Event title is required';
    if (title.trim().length < 3) return 'Title must be at least 3 characters';
    if (title.length > 100) return 'Title must be less than 100 characters';
    return null;
  }

  /// Validates event description (required, min 10, max 1000 characters).
  static String? validateEventDescription(String description) {
    if (description.trim().isEmpty) return 'Description is required';
    if (description.trim().length < 10) {
      return 'Description must be at least 10 characters';
    }
    if (description.length > 1000) {
      return 'Description must be less than 1000 characters';
    }
    return null;
  }

  /// Validates event location (required, min 3 characters).
  static String? validateEventLocation(String location) {
    if (location.trim().isEmpty) return 'Location is required';
    if (location.trim().length < 3) return 'Location must be at least 3 characters';
    return null;
  }

  /// Validates event date string is in yyyy-MM-dd format and not in the past.
  static String? validateEventDate(String date) {
    if (date.trim().isEmpty) return 'Date is required';
    // Validate format
    final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRegex.hasMatch(date)) return 'Date must be in yyyy-MM-dd format';
    // Validate it parses and is not in the past
    try {
      final parsed = DateTime.parse(date);
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      if (parsed.isBefore(todayOnly)) return 'Date cannot be in the past';
    } catch (_) {
      return 'Invalid date';
    }
    return null;
  }

  /// Validates event time string is in HH:mm format.
  static String? validateEventTime(String time) {
    if (time.trim().isEmpty) return 'Time is required';
    final timeRegex = RegExp(r'^\d{2}:\d{2}$');
    if (!timeRegex.hasMatch(time)) return 'Time must be in HH:mm format';
    // Validate hours and minutes are in range
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? -1;
    final minute = int.tryParse(parts[1]) ?? -1;
    if (hour < 0 || hour > 23) return 'Hour must be between 00 and 23';
    if (minute < 0 || minute > 59) return 'Minutes must be between 00 and 59';
    return null;
  }

  /// Validates event capacity is a positive integer within a reasonable range.
  static String? validateCapacity(String capacityStr) {
    if (capacityStr.trim().isEmpty) return 'Capacity is required';
    final capacity = int.tryParse(capacityStr);
    if (capacity == null) return 'Please enter a valid number';
    if (capacity < 1) return 'Capacity must be at least 1';
    if (capacity > 10000) return 'Capacity cannot exceed 10,000';
    return null;
  }
}
