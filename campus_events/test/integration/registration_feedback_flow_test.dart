import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/feedback_model.dart';
import 'package:campus_events/services/mock/mock_auth_service.dart';
import 'package:campus_events/services/mock/mock_event_service.dart';
import 'package:campus_events/services/mock/mock_feedback_service.dart';
import 'package:campus_events/providers/auth_provider.dart';
import 'package:campus_events/providers/event_provider.dart';
import 'package:campus_events/providers/feedback_provider.dart';

/// ============================================================
/// TEST PART 12: Registration ↔ Registered Events ↔ Feedback
///               End-to-End Integration Tests
/// ============================================================
/// Verifies the full user flow:
///   Login → Browse events → Register → See in "My Registered Events"
///   → Give feedback → Cancel registration → Verify removal

void main() {
  group('Registration → Registered Events Flow', () {
    late MockAuthService authService;
    late MockEventService eventService;
    late AuthProvider authProvider;
    late EventProvider eventProvider;

    setUp(() async {
      authService = MockAuthService();
      eventService = MockEventService();
      authProvider = AuthProvider(authService);
      eventProvider = EventProvider(eventService);

      // Login as user1 (John Doe)
      await authProvider.login('john@university.edu', 'password123');
    });

    // 11.1 Pre-existing registrations show in registered events
    test('pre-existing registrations are visible', () async {
      final userId = authProvider.currentUser!.uid;
      await eventProvider.loadRegisteredEvents(userId);

      final ids = eventProvider.registeredEvents.map((e) => e.id).toSet();
      expect(ids, contains('evt1'));
      expect(ids, contains('evt3'));
    });

    // 11.2 Register for new event and see it in registered events
    test('new registration appears in registeredEvents', () async {
      final userId = authProvider.currentUser!.uid;
      final name = authProvider.currentUser!.name;

      // Load initial registered events
      await eventProvider.loadRegisteredEvents(userId);
      final beforeCount = eventProvider.registeredEvents.length;
      expect(eventProvider.registeredEvents.map((e) => e.id),
          isNot(contains('evt5')));

      // Register for Career Fair
      final success =
          await eventProvider.registerForEvent(userId, name, 'evt5');
      expect(success, true);

      // registeredEvents should be auto-refreshed by the provider
      expect(eventProvider.registeredEvents.length, beforeCount + 1);
      expect(
          eventProvider.registeredEvents.map((e) => e.id), contains('evt5'));
    });

    // 11.3 Cancel registration removes from registered events
    test('cancellation removes event from registeredEvents', () async {
      final userId = authProvider.currentUser!.uid;

      await eventProvider.loadRegisteredEvents(userId);
      expect(eventProvider.registeredEvents.map((e) => e.id),
          contains('evt1'));
      final beforeCount = eventProvider.registeredEvents.length;

      // Cancel evt1
      final success = await eventProvider.cancelRegistration(userId, 'evt1');
      expect(success, true);

      // registeredEvents should be auto-refreshed
      expect(eventProvider.registeredEvents.length, beforeCount - 1);
      expect(eventProvider.registeredEvents.map((e) => e.id),
          isNot(contains('evt1')));
    });

    // 11.4 Registered event details are accessible
    test('registered event details load correctly', () async {
      final userId = authProvider.currentUser!.uid;
      await eventProvider.loadRegisteredEvents(userId);

      final registeredEvent = eventProvider.registeredEvents.first;
      await eventProvider.loadEventById(registeredEvent.id);
      expect(eventProvider.selectedEvent, isNotNull);
      expect(eventProvider.selectedEvent!.title, registeredEvent.title);
    });

    // 11.5 isUserRegistered matches registered events list
    test('isUserRegistered matches registeredEvents list', () async {
      final userId = authProvider.currentUser!.uid;
      await eventProvider.loadRegisteredEvents(userId);

      for (final event in eventProvider.registeredEvents) {
        expect(eventProvider.isUserRegistered(userId, event.id), true);
      }

      // Unregistered events should return false
      expect(eventProvider.isUserRegistered(userId, 'evt5'), false);
    });
  });

  group('Registered User → Feedback Flow', () {
    late MockAuthService authService;
    late MockEventService eventService;
    late MockFeedbackService feedbackService;
    late AuthProvider authProvider;
    late EventProvider eventProvider;
    late FeedbackProvider feedbackProvider;

    setUp(() async {
      authService = MockAuthService();
      eventService = MockEventService();
      feedbackService = MockFeedbackService();
      authProvider = AuthProvider(authService);
      eventProvider = EventProvider(eventService);
      feedbackProvider = FeedbackProvider(feedbackService);

      // Login as user1
      await authProvider.login('john@university.edu', 'password123');
    });

    // 11.6 Registered user can submit feedback for their event
    test('registered user can submit feedback for registered event', () async {
      final userId = authProvider.currentUser!.uid;

      // Verify user1 is registered for evt3
      expect(eventProvider.isUserRegistered(userId, 'evt3'), true);

      // Submit feedback for evt3
      final success = await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt3',
        userId: userId,
        userName: authProvider.currentUser!.name,
        rating: 5,
        comment: 'The Tech Symposium was amazing! Great speakers.',
      ));
      expect(success, true);
      expect(feedbackProvider.isSubmitted, true);
    });

    // 11.7 Feedback appears in event's feedback list
    test('submitted feedback appears in event feedback list', () async {
      final userId = authProvider.currentUser!.uid;

      await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt3',
        userId: userId,
        userName: 'John Doe',
        rating: 4,
        comment: 'Really enjoyed the networking sessions!',
      ));

      await feedbackProvider.loadFeedback('evt3');
      expect(feedbackProvider.feedbackList, isNotEmpty);
      expect(
          feedbackProvider.feedbackList.any((f) => f.userId == userId), true);
    });

    // 11.8 Duplicate feedback is prevented
    test('duplicate feedback submission throws error', () async {
      // user1 already has feedback for evt1 (pre-existing mock data)
      expect(feedbackProvider.hasUserSubmitted('user1', 'evt1'), true);

      final success = await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt1',
        userId: 'user1',
        userName: 'John Doe',
        rating: 3,
        comment: 'Trying to submit again...',
      ));
      expect(success, false);
      expect(feedbackProvider.error, isNotNull);
      expect(feedbackProvider.error, contains('already submitted'));
    });

    // 11.9 Feedback state resets correctly for new event
    test('feedback state resets for new event submission', () async {
      // Submit feedback for evt3
      await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt3',
        userId: 'user1',
        userName: 'John Doe',
        rating: 5,
        comment: 'Great event!',
      ));
      expect(feedbackProvider.isSubmitted, true);

      // Reset state
      feedbackProvider.resetState();
      expect(feedbackProvider.isSubmitted, false);
      expect(feedbackProvider.error, isNull);
      expect(feedbackProvider.feedbackList, isEmpty);
    });

    // 11.10 User can check feedback status before submitting
    test('hasUserSubmitted correctly indicates feedback status', () async {
      // user1 has feedback for evt1 but not evt3
      expect(feedbackProvider.hasUserSubmitted('user1', 'evt1'), true);
      expect(feedbackProvider.hasUserSubmitted('user1', 'evt3'), false);

      // Submit feedback for evt3
      await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt3',
        userId: 'user1',
        userName: 'John Doe',
        rating: 4,
        comment: 'Excellent!',
      ));

      // Now user1 has feedback for evt3 too
      expect(feedbackProvider.hasUserSubmitted('user1', 'evt3'), true);
    });
  });

  group('Full Registration + Feedback Journey', () {
    late MockAuthService authService;
    late MockEventService eventService;
    late MockFeedbackService feedbackService;
    late AuthProvider authProvider;
    late EventProvider eventProvider;
    late FeedbackProvider feedbackProvider;

    setUp(() async {
      authService = MockAuthService();
      eventService = MockEventService();
      feedbackService = MockFeedbackService();
      authProvider = AuthProvider(authService);
      eventProvider = EventProvider(eventService);
      feedbackProvider = FeedbackProvider(feedbackService);
    });

    // 11.11 Complete journey: login → register → view → feedback
    test('complete user journey from login to feedback', () async {
      // Step 1: Login
      final loginSuccess =
          await authProvider.login('jane@university.edu', 'password123');
      expect(loginSuccess, true);
      expect(authProvider.currentUser!.name, 'Jane Smith');
      final userId = authProvider.currentUser!.uid;

      // Step 2: Browse events
      await eventProvider.loadEvents();
      expect(eventProvider.events, isNotEmpty);

      // Step 3: Register for Yoga & Wellness Day (evt9)
      expect(eventProvider.isUserRegistered(userId, 'evt9'), false);
      final regSuccess = await eventProvider.registerForEvent(
          userId, 'Jane Smith', 'evt9');
      expect(regSuccess, true);

      // Step 4: Verify in registered events
      expect(eventProvider.registeredEvents.map((e) => e.id),
          contains('evt9'));

      // Step 5: View event details
      await eventProvider.loadEventById('evt9');
      expect(eventProvider.selectedEvent!.title, 'Yoga & Wellness Day');

      // Step 6: Submit feedback
      final fbSuccess = await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt9',
        userId: userId,
        userName: 'Jane Smith',
        rating: 5,
        comment: 'Very relaxing and refreshing wellness session!',
      ));
      expect(fbSuccess, true);

      // Step 7: Verify feedback
      await feedbackProvider.loadFeedback('evt9');
      expect(feedbackProvider.feedbackList.any((f) => f.userId == userId),
          true);
      expect(feedbackProvider.hasUserSubmitted(userId, 'evt9'), true);
    });

    // 11.12 Cancel registration after feedback keeps feedback
    test('cancelling registration preserves submitted feedback', () async {
      await authProvider.login('john@university.edu', 'password123');
      final userId = authProvider.currentUser!.uid;

      // user1 is registered for evt1 and has feedback for evt1
      expect(eventProvider.isUserRegistered(userId, 'evt1'), true);
      expect(feedbackProvider.hasUserSubmitted(userId, 'evt1'), true);

      // Cancel registration
      await eventProvider.cancelRegistration(userId, 'evt1');
      expect(eventProvider.isUserRegistered(userId, 'evt1'), false);

      // Feedback should still exist
      expect(feedbackProvider.hasUserSubmitted(userId, 'evt1'), true);
      final list = await feedbackService.getFeedbackForEvent('evt1');
      expect(list.any((f) => f.userId == userId), true);
    });

    // 11.13 Register for multiple events, all show in registered list
    test('registering for multiple events shows all', () async {
      await authProvider.login('jane@university.edu', 'password123');
      final userId = authProvider.currentUser!.uid;

      // Jane initially has evt2
      await eventProvider.loadRegisteredEvents(userId);
      expect(eventProvider.registeredEvents.map((e) => e.id),
          contains('evt2'));

      // Register for 3 more events
      await eventProvider.registerForEvent(userId, 'Jane Smith', 'evt4');
      await eventProvider.registerForEvent(userId, 'Jane Smith', 'evt7');
      await eventProvider.registerForEvent(userId, 'Jane Smith', 'evt9');

      // All 4 should be in the registered list
      final ids = eventProvider.registeredEvents.map((e) => e.id).toSet();
      expect(ids, containsAll(['evt2', 'evt4', 'evt7', 'evt9']));
      expect(eventProvider.registeredEvents.length, 4);
    });

    // 11.14 Give feedback for multiple registered events
    test('feedback for multiple registered events works', () async {
      await authProvider.login('jane@university.edu', 'password123');
      final userId = authProvider.currentUser!.uid;

      // Register for events
      await eventProvider.registerForEvent(userId, 'Jane Smith', 'evt4');
      await eventProvider.registerForEvent(userId, 'Jane Smith', 'evt7');

      // Submit feedback for each
      await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt4',
        userId: userId,
        userName: 'Jane Smith',
        rating: 4,
        comment: 'Great basketball tournament!',
      ));

      feedbackProvider.resetState();

      await feedbackProvider.submitFeedback(FeedbackModel(
        eventId: 'evt7',
        userId: userId,
        userName: 'Jane Smith',
        rating: 5,
        comment: 'Spring Music Festival was fantastic!',
      ));

      // Verify both feedbacks exist
      expect(feedbackProvider.hasUserSubmitted(userId, 'evt4'), true);
      expect(feedbackProvider.hasUserSubmitted(userId, 'evt7'), true);
    });

    // 11.15 Registered events count matches expectations
    test('registered events count updates correctly', () async {
      await authProvider.login('john@university.edu', 'password123');
      final userId = authProvider.currentUser!.uid;

      await eventProvider.loadRegisteredEvents(userId);
      final initialCount = eventProvider.registeredEvents.length;
      expect(initialCount, 2); // evt1 and evt3

      // Register for one more
      await eventProvider.registerForEvent(userId, 'John Doe', 'evt4');
      expect(eventProvider.registeredEvents.length, initialCount + 1);

      // Cancel one
      await eventProvider.cancelRegistration(userId, 'evt1');
      expect(eventProvider.registeredEvents.length, initialCount);
    });
  });
}
