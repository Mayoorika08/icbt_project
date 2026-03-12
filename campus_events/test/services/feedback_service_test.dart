import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/feedback_model.dart';
import 'package:campus_events/services/mock/mock_feedback_service.dart';

/// ============================================================
/// TEST PART 9: Feedback Service Tests
/// ============================================================

void main() {
  group('FeedbackService', () {
    late MockFeedbackService service;

    setUp(() {
      service = MockFeedbackService();
    });

    // 7.1 getFeedbackForEvent returns feedback for evt1
    test('getFeedbackForEvent returns feedback for evt1', () async {
      final list = await service.getFeedbackForEvent('evt1');
      expect(list, isNotEmpty);
      expect(list.every((f) => f.eventId == 'evt1'), true);
    });

    // 7.2 getFeedbackForEvent returns empty for event with no feedback
    test('getFeedbackForEvent returns empty for unknown event', () async {
      final list = await service.getFeedbackForEvent('evt99');
      expect(list, isEmpty);
    });

    // 7.3 hasUserSubmittedFeedback returns true for user1 on evt1
    test('hasUserSubmittedFeedback true for existing', () {
      expect(service.hasUserSubmittedFeedback('user1', 'evt1'), true);
    });

    // 7.4 hasUserSubmittedFeedback returns false for new combo
    test('hasUserSubmittedFeedback false for new combo', () {
      expect(service.hasUserSubmittedFeedback('user1', 'evt5'), false);
    });

    // 7.5 submitFeedback prevents duplicate
    test('submitFeedback throws on duplicate', () async {
      final duplicate = FeedbackModel(
        eventId: 'evt1',
        userId: 'user1',
        userName: 'John',
        rating: 3,
        comment: 'Trying again...',
      );
      expect(
        () => service.submitFeedback(duplicate),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('already submitted'))),
      );
    });

    // 7.6 submitFeedback succeeds for new feedback
    test('submitFeedback succeeds for new entry', () async {
      final fb = FeedbackModel(
        eventId: 'evt_new',
        userId: 'user_new',
        userName: 'New User',
        rating: 4,
        comment: 'Great event with lots of activities!',
      );
      final saved = await service.submitFeedback(fb);
      expect(saved.id, isNotEmpty);
      expect(saved.rating, 4);
    });

    // 7.7 Submitted feedback is retrievable
    test('submitted feedback is retrievable', () async {
      final fb = FeedbackModel(
        eventId: 'evt_7_7',
        userId: 'user_7_7',
        userName: 'Retrieve Test',
        rating: 5,
        comment: 'Amazing experience! Would recommend.',
      );
      await service.submitFeedback(fb);
      final list = await service.getFeedbackForEvent('evt_7_7');
      expect(list.any((f) => f.userId == 'user_7_7'), true);
    });

    // 7.8 hasUserSubmittedFeedback updates after submit
    test('hasUserSubmittedFeedback true after submission', () async {
      expect(service.hasUserSubmittedFeedback('user_7_8', 'evt_7_8'), false);
      await service.submitFeedback(FeedbackModel(
        eventId: 'evt_7_8',
        userId: 'user_7_8',
        userName: 'Status',
        rating: 3,
        comment: 'Decent event, could improve schedule.',
      ));
      expect(service.hasUserSubmittedFeedback('user_7_8', 'evt_7_8'), true);
    });

    // 7.9 Mock data has user2 feedback for evt2
    test('mock data has user2 feedback for evt2', () {
      expect(service.hasUserSubmittedFeedback('user2', 'evt2'), true);
    });

    // 7.10 Mock feedback for evt1 has rating 5
    test('mock feedback for evt1 has rating 5', () async {
      final list = await service.getFeedbackForEvent('evt1');
      final fb = list.first;
      expect(fb.rating, 5);
      expect(fb.userName, 'John Doe');
    });

    // ── New: Feedback for registered events ──

    // 7.11 User can submit feedback for any event they registered for
    test('user can submit feedback for a registered event', () async {
      final fb = FeedbackModel(
        eventId: 'evt3',
        userId: 'user1',
        userName: 'John Doe',
        rating: 4,
        comment: 'Great tech symposium with excellent speakers!',
      );
      final saved = await service.submitFeedback(fb);
      expect(saved.id, isNotEmpty);
      expect(saved.eventId, 'evt3');
      expect(saved.rating, 4);

      // Verify it's retrievable
      final list = await service.getFeedbackForEvent('evt3');
      expect(list.any((f) => f.userId == 'user1'), true);
    });

    // 7.12 Feedback with different ratings is stored correctly
    test('feedback with different ratings stored correctly', () async {
      for (int rating = 1; rating <= 5; rating++) {
        await service.submitFeedback(FeedbackModel(
          eventId: 'evt_rating_$rating',
          userId: 'user_rate_$rating',
          userName: 'Rater $rating',
          rating: rating,
          comment: 'Rating $rating feedback',
        ));
      }

      for (int rating = 1; rating <= 5; rating++) {
        final list = await service.getFeedbackForEvent('evt_rating_$rating');
        expect(list.first.rating, rating);
      }
    });

    // 7.13 Multiple users can give feedback for same event
    test('multiple users can give feedback for same event', () async {
      await service.submitFeedback(FeedbackModel(
        eventId: 'evt_multi',
        userId: 'userA',
        userName: 'User A',
        rating: 5,
        comment: 'Loved it!',
      ));
      await service.submitFeedback(FeedbackModel(
        eventId: 'evt_multi',
        userId: 'userB',
        userName: 'User B',
        rating: 3,
        comment: 'It was okay.',
      ));

      final list = await service.getFeedbackForEvent('evt_multi');
      expect(list.length, 2);
      expect(list.map((f) => f.userId).toSet(), {'userA', 'userB'});
    });

    // 7.14 Feedback comment is preserved exactly
    test('feedback comment is preserved exactly', () async {
      const longComment =
          'This event was incredibly well-organized. The speakers were knowledgeable and the Q&A session was very insightful. Would definitely attend again!';
      final fb = FeedbackModel(
        eventId: 'evt_comment',
        userId: 'user_comment',
        userName: 'Comment Tester',
        rating: 5,
        comment: longComment,
      );
      await service.submitFeedback(fb);
      final list = await service.getFeedbackForEvent('evt_comment');
      expect(list.first.comment, longComment);
    });
  });
}
