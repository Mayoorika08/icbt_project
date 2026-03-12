import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/config/constants.dart';

/// ============================================================
/// TEST PART 5: Constants & Configuration Tests
/// ============================================================

void main() {
  group('Constants', () {
    // 9.1 Event categories
    test('eventCategories first entry is All', () {
      expect(Constants.eventCategories.first, 'All');
    });

    test('eventCategories has 7 categories', () {
      expect(Constants.eventCategories.length, 7);
    });

    test('eventCategories contains all required', () {
      final required = ['All', 'Academic', 'Sports', 'Cultural',
          'Workshop', 'Social', 'Career'];
      for (final cat in required) {
        expect(Constants.eventCategories, contains(cat),
            reason: 'Missing: $cat');
      }
    });

    test('eventCategories has no duplicates', () {
      expect(Constants.eventCategories.length,
          Constants.eventCategories.toSet().length);
    });

    // 9.2 Password constraints
    test('minPasswordLength is 6', () {
      expect(Constants.minPasswordLength, 6);
    });

    test('maxPasswordLength is 50', () {
      expect(Constants.maxPasswordLength, 50);
    });

    test('min password < max password', () {
      expect(Constants.minPasswordLength,
          lessThan(Constants.maxPasswordLength));
    });

    // 9.3 Name constraints
    test('minNameLength is 2', () {
      expect(Constants.minNameLength, 2);
    });

    test('maxNameLength is 100', () {
      expect(Constants.maxNameLength, 100);
    });

    test('min name < max name', () {
      expect(Constants.minNameLength, lessThan(Constants.maxNameLength));
    });

    // 9.4 Feedback constraints
    test('minFeedbackLength is 10', () {
      expect(Constants.minFeedbackLength, 10);
    });

    test('maxFeedbackLength is 500', () {
      expect(Constants.maxFeedbackLength, 500);
    });

    test('min feedback < max feedback', () {
      expect(Constants.minFeedbackLength,
          lessThan(Constants.maxFeedbackLength));
    });

    // 9.5 Search
    test('maxSearchLength is 100', () {
      expect(Constants.maxSearchLength, 100);
    });

    // 9.6 Rating range
    test('minRating is 1', () {
      expect(Constants.minRating, 1);
    });

    test('maxRating is 5', () {
      expect(Constants.maxRating, 5);
    });

    test('rating range has 5 values', () {
      final range = List.generate(
          Constants.maxRating - Constants.minRating + 1,
          (i) => Constants.minRating + i);
      expect(range.length, 5);
    });

    // 9.7 Network config
    test('networkTimeoutMs is 10 seconds', () {
      expect(Constants.networkTimeoutMs, 10000);
    });

    test('simulatedNetworkDelayMs is positive', () {
      expect(Constants.simulatedNetworkDelayMs, greaterThan(0));
    });

    test('simulated delay < timeout', () {
      expect(Constants.simulatedNetworkDelayMs,
          lessThan(Constants.networkTimeoutMs));
    });

    // 9.8 Current date
    test('currentDate follows yyyy-MM-dd format', () {
      expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(Constants.currentDate),
          true);
    });

    test('currentDate is 2026-03-02', () {
      expect(Constants.currentDate, '2026-03-02');
    });

    // 9.9 All minimums positive
    test('all minimum constraints are positive', () {
      expect(Constants.minPasswordLength, greaterThan(0));
      expect(Constants.minNameLength, greaterThan(0));
      expect(Constants.minFeedbackLength, greaterThan(0));
      expect(Constants.minRating, greaterThan(0));
    });
  });
}
