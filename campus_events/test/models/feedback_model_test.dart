import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/feedback_model.dart';

/// ============================================================
/// TEST PART 3: Feedback Model Tests
/// ============================================================
/// Tests FeedbackModel data class: defaults, copyWith,
/// toMap/fromMap serialization, equality, hashCode, toString.

void main() {
  group('FeedbackModel', () {
    // 3.1 Default values
    test('default constructor sets correct initial values', () {
      const fb = FeedbackModel();
      expect(fb.id, '');
      expect(fb.eventId, '');
      expect(fb.userId, '');
      expect(fb.userName, '');
      expect(fb.rating, 0);
      expect(fb.comment, '');
      expect(fb.timestamp, 0);
    });

    // 3.2 All fields
    test('constructor with all fields', () {
      const fb = FeedbackModel(
        id: 'fb1',
        eventId: 'e1',
        userId: 'u1',
        userName: 'Tester',
        rating: 5,
        comment: 'Excellent!',
        timestamp: 999999,
      );
      expect(fb.id, 'fb1');
      expect(fb.eventId, 'e1');
      expect(fb.userId, 'u1');
      expect(fb.userName, 'Tester');
      expect(fb.rating, 5);
      expect(fb.comment, 'Excellent!');
      expect(fb.timestamp, 999999);
    });

    // 3.3 Rating boundary - min valid
    test('rating of 1 is valid minimum', () {
      const fb = FeedbackModel(rating: 1);
      expect(fb.rating, 1);
    });

    // 3.4 Rating boundary - max valid
    test('rating of 5 is valid maximum', () {
      const fb = FeedbackModel(rating: 5);
      expect(fb.rating, 5);
    });

    // 3.5 Rating zero (default / not yet rated)
    test('rating of 0 is default', () {
      const fb = FeedbackModel();
      expect(fb.rating, 0);
    });

    // 3.6 copyWith creates modified copy
    test('copyWith creates modified copy', () {
      const original = FeedbackModel(id: 'fb1', rating: 3, comment: 'OK');
      final copy = original.copyWith(rating: 5, comment: 'Great!');
      expect(copy.id, 'fb1');
      expect(copy.rating, 5);
      expect(copy.comment, 'Great!');
    });

    // 3.7 copyWith with no args returns equal
    test('copyWith with no args returns equal feedback', () {
      const original = FeedbackModel(id: 'fb1', rating: 4);
      final copy = original.copyWith();
      expect(copy, equals(original));
    });

    // 3.8 toMap serializes all fields
    test('toMap serializes all fields correctly', () {
      const fb = FeedbackModel(
        id: 'fb1',
        eventId: 'e1',
        userId: 'u1',
        userName: 'Test',
        rating: 4,
        comment: 'Good event',
        timestamp: 12345,
      );
      final map = fb.toMap();
      expect(map['eventId'], 'e1');
      expect(map['userId'], 'u1');
      expect(map['userName'], 'Test');
      expect(map['rating'], 4);
      expect(map['comment'], 'Good event');
      expect(map['timestamp'], 12345);
      // id is not in toMap (Firestore doc ID)
      expect(map.containsKey('id'), false);
    });

    // 3.9 fromMap deserializes correctly
    test('fromMap deserializes correctly', () {
      final map = {
        'eventId': 'e2',
        'userId': 'u2',
        'userName': 'User',
        'rating': 3,
        'comment': 'Average',
        'timestamp': 6789,
      };
      final fb = FeedbackModel.fromMap(map, 'fb99');
      expect(fb.id, 'fb99');
      expect(fb.eventId, 'e2');
      expect(fb.userId, 'u2');
      expect(fb.userName, 'User');
      expect(fb.rating, 3);
      expect(fb.comment, 'Average');
      expect(fb.timestamp, 6789);
    });

    // 3.10 fromMap with missing fields uses defaults
    test('fromMap with empty map uses defaults', () {
      final fb = FeedbackModel.fromMap({});
      expect(fb.id, '');
      expect(fb.rating, 0);
      expect(fb.comment, '');
    });

    // 3.11 toMap → fromMap round-trip
    test('toMap → fromMap round-trip preserves data', () {
      const original = FeedbackModel(
        id: 'fb1',
        eventId: 'e1',
        userId: 'u1',
        userName: 'Test',
        rating: 4,
        comment: 'Good',
        timestamp: 100,
      );
      final roundTrip = FeedbackModel.fromMap(original.toMap(), 'fb1');
      expect(roundTrip, equals(original));
    });

    // 3.12 Equality
    test('two feedback with same fields are equal', () {
      const a = FeedbackModel(id: 'fb1', eventId: 'e1', userId: 'u1',
          rating: 5, comment: 'Great');
      const b = FeedbackModel(id: 'fb1', eventId: 'e1', userId: 'u1',
          rating: 5, comment: 'Great');
      expect(a, equals(b));
    });

    // 3.13 Inequality by rating
    test('two feedback with different ratings are not equal', () {
      const a = FeedbackModel(id: 'fb1', rating: 5);
      const b = FeedbackModel(id: 'fb1', rating: 3);
      expect(a, isNot(equals(b)));
    });

    // 3.14 Inequality by comment
    test('two feedback with different comments are not equal', () {
      const a = FeedbackModel(id: 'fb1', comment: 'Good');
      const b = FeedbackModel(id: 'fb1', comment: 'Bad');
      expect(a, isNot(equals(b)));
    });

    // 3.15 hashCode consistency
    test('equal feedback have same hashCode', () {
      const a = FeedbackModel(id: 'fb1', rating: 5, comment: 'X');
      const b = FeedbackModel(id: 'fb1', rating: 5, comment: 'X');
      expect(a.hashCode, equals(b.hashCode));
    });

    // 3.16 Long comment handling
    test('handles long comment text', () {
      final longComment = 'A' * 500;
      final fb = FeedbackModel(comment: longComment);
      expect(fb.comment.length, 500);
    });

    // 3.17 toString
    test('toString contains key info', () {
      const fb = FeedbackModel(id: 'fb1', eventId: 'e1', userId: 'u1', rating: 4);
      final str = fb.toString();
      expect(str, contains('fb1'));
      expect(str, contains('e1'));
      expect(str, contains('4'));
    });
  });
}
