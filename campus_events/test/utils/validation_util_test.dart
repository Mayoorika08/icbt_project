import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/utils/validation_util.dart';
import 'package:campus_events/config/constants.dart';

/// ============================================================
/// TEST PART 4: Validation Utility Tests
/// ============================================================

void main() {
  // ========== 4.1 EMAIL VALIDATION ==========
  group('validateEmail', () {
    test('returns null for valid email', () {
      expect(ValidationUtil.validateEmail('test@university.edu'), isNull);
    });

    test('returns error for blank email', () {
      expect(ValidationUtil.validateEmail(''), 'Email is required');
    });

    test('returns error for whitespace-only email', () {
      expect(ValidationUtil.validateEmail('   '), 'Email is required');
    });

    test('returns error for email without @', () {
      expect(ValidationUtil.validateEmail('testuniversity.edu'),
          'Please enter a valid email address');
    });

    test('returns error for email without domain extension', () {
      expect(ValidationUtil.validateEmail('test@'),
          'Please enter a valid email address');
    });

    test('accepts complex valid email', () {
      expect(ValidationUtil.validateEmail('user.name+tag@example.co'), isNull);
    });
  });

  // ========== 4.2 PASSWORD VALIDATION ==========
  group('validatePassword', () {
    test('returns null for valid password', () {
      expect(ValidationUtil.validatePassword('password123'), isNull);
    });

    test('returns error for empty password', () {
      expect(ValidationUtil.validatePassword(''), 'Password is required');
    });

    test('returns error for short password', () {
      final result = ValidationUtil.validatePassword('abc');
      expect(result, isNotNull);
      expect(result, contains('at least ${Constants.minPasswordLength}'));
    });

    test('returns error at min length minus one', () {
      final short = 'a' * (Constants.minPasswordLength - 1);
      expect(ValidationUtil.validatePassword(short), isNotNull);
    });

    test('returns null at exactly min length', () {
      final valid = 'a' * Constants.minPasswordLength;
      expect(ValidationUtil.validatePassword(valid), isNull);
    });

    test('returns error for overly long password', () {
      final long = 'a' * (Constants.maxPasswordLength + 1);
      final result = ValidationUtil.validatePassword(long);
      expect(result, isNotNull);
      expect(result, contains('less than ${Constants.maxPasswordLength}'));
    });

    test('returns null at max length', () {
      final max = 'a' * Constants.maxPasswordLength;
      expect(ValidationUtil.validatePassword(max), isNull);
    });
  });

  // ========== 4.3 NAME VALIDATION ==========
  group('validateName', () {
    test('returns null for valid name', () {
      expect(ValidationUtil.validateName('John Doe'), isNull);
    });

    test('returns error for blank name', () {
      expect(ValidationUtil.validateName(''), 'Name is required');
    });

    test('returns error for single character', () {
      final result = ValidationUtil.validateName('A');
      expect(result, contains('at least ${Constants.minNameLength}'));
    });

    test('returns null at min length', () {
      expect(ValidationUtil.validateName('AB'), isNull);
    });

    test('returns error exceeding max length', () {
      final long = 'A' * (Constants.maxNameLength + 1);
      expect(ValidationUtil.validateName(long), isNotNull);
    });
  });

  // ========== 4.4 STUDENT ID VALIDATION ==========
  group('validateStudentId', () {
    test('returns null for valid student ID', () {
      expect(ValidationUtil.validateStudentId('STU001'), isNull);
    });

    test('returns error for blank student ID', () {
      expect(ValidationUtil.validateStudentId(''), 'Student ID is required');
    });

    test('returns error for too short student ID', () {
      expect(ValidationUtil.validateStudentId('AB'),
          'Please enter a valid Student ID');
    });

    test('returns null for 3-char student ID', () {
      expect(ValidationUtil.validateStudentId('ABC'), isNull);
    });
  });

  // ========== 4.5 FEEDBACK COMMENT VALIDATION ==========
  group('validateFeedbackComment', () {
    test('returns null for valid comment', () {
      expect(ValidationUtil.validateFeedbackComment(
          'This was a fantastic event with great speakers!'), isNull);
    });

    test('returns error for blank comment', () {
      expect(ValidationUtil.validateFeedbackComment(''),
          'Please write a comment');
    });

    test('returns error for too short comment', () {
      final result = ValidationUtil.validateFeedbackComment('Good');
      expect(result, contains('at least ${Constants.minFeedbackLength}'));
    });

    test('returns null at min length', () {
      final comment = 'A' * Constants.minFeedbackLength;
      expect(ValidationUtil.validateFeedbackComment(comment), isNull);
    });

    test('returns error for overly long comment', () {
      final long = 'A' * (Constants.maxFeedbackLength + 1);
      expect(ValidationUtil.validateFeedbackComment(long), isNotNull);
    });

    test('returns null at max length', () {
      final comment = 'A' * Constants.maxFeedbackLength;
      expect(ValidationUtil.validateFeedbackComment(comment), isNull);
    });
  });

  // ========== 4.6 RATING VALIDATION ==========
  group('validateRating', () {
    test('returns null for valid ratings 1-5', () {
      for (var r = 1; r <= 5; r++) {
        expect(ValidationUtil.validateRating(r), isNull,
            reason: 'Rating $r should be valid');
      }
    });

    test('returns error for rating 0', () {
      expect(ValidationUtil.validateRating(0), 'Please select a rating');
    });

    test('returns error for negative rating', () {
      expect(ValidationUtil.validateRating(-1), isNotNull);
    });

    test('returns error for rating above max', () {
      expect(ValidationUtil.validateRating(6), 'Invalid rating value');
    });
  });

  // ========== 4.7 CONFIRM PASSWORD VALIDATION ==========
  group('validateConfirmPassword', () {
    test('returns null when passwords match', () {
      expect(
          ValidationUtil.validateConfirmPassword('abc123', 'abc123'), isNull);
    });

    test('returns error for blank confirm', () {
      expect(ValidationUtil.validateConfirmPassword('abc123', ''),
          'Please confirm your password');
    });

    test('returns error when passwords do not match', () {
      expect(ValidationUtil.validateConfirmPassword('abc123', 'xyz789'),
          'Passwords do not match');
    });

    test('is case sensitive', () {
      expect(ValidationUtil.validateConfirmPassword('Password', 'password'),
          'Passwords do not match');
    });
  });
}
