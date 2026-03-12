import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/feedback_model.dart';
import 'package:campus_events/services/mock/mock_auth_service.dart';
import 'package:campus_events/services/mock/mock_event_service.dart';
import 'package:campus_events/services/mock/mock_feedback_service.dart';
import 'package:campus_events/providers/auth_provider.dart';
import 'package:campus_events/providers/event_provider.dart';
import 'package:campus_events/providers/feedback_provider.dart';

/// ============================================================
/// TEST PART 11: Provider (State Management) Tests
/// ============================================================
/// Tests all three providers: AuthProvider, EventProvider,
/// FeedbackProvider — verifying state transitions, error handling,
/// loading flags, and ChangeNotifier behaviour.

void main() {
  // ===================================================================
  //  11-A: AuthProvider Tests
  // ===================================================================
  group('AuthProvider', () {
    late MockAuthService authService;
    late AuthProvider provider;

    setUp(() {
      authService = MockAuthService();
      provider = AuthProvider(authService);
    });

    // 11A.1 Initial state
    test('initial state: not logged in, no error, not loading', () {
      expect(provider.isLoggedIn, false);
      expect(provider.currentUser, isNull);
      expect(provider.isLoading, false);
      expect(provider.error, isNull);
    });

    // 11A.2 Successful login
    test('login succeeds with valid credentials', () async {
      final result = await provider.login('john@university.edu', 'password123');
      expect(result, true);
      expect(provider.isLoggedIn, true);
      expect(provider.currentUser!.name, 'John Doe');
      expect(provider.error, isNull);
      expect(provider.isLoading, false);
    });

    // 11A.3 Failed login sets error
    test('login failure sets error and returns false', () async {
      final result = await provider.login('unknown@x.edu', 'password123');
      expect(result, false);
      expect(provider.isLoggedIn, false);
      expect(provider.error, isNotNull);
      expect(provider.isLoading, false);
    });

    // 11A.4 Login with wrong password
    test('login with wrong password returns false', () async {
      final result =
          await provider.login('john@university.edu', 'wrongpassword');
      expect(result, false);
      expect(provider.error, isNotNull);
    });

    // 11A.5 Register succeeds
    test('register succeeds and auto-logs in', () async {
      final result =
          await provider.register('New', 'new@x.edu', 'pass1234', 'S99');
      expect(result, true);
      expect(provider.isLoggedIn, true);
      expect(provider.currentUser!.email, 'new@x.edu');
    });

    // 11A.6 Register with duplicate email fails
    test('register with duplicate email returns false', () async {
      final result = await provider.register(
          'Dup', 'john@university.edu', 'pass1234', 'S88');
      expect(result, false);
      expect(provider.error, contains('already registered'));
    });

    // 11A.7 Logout clears user
    test('logout clears current user', () async {
      await provider.login('john@university.edu', 'password123');
      expect(provider.isLoggedIn, true);
      await provider.logout();
      expect(provider.isLoggedIn, false);
      expect(provider.currentUser, isNull);
    });

    // 11A.8 clearError clears error
    test('clearError removes current error', () async {
      await provider.login('bad@x.edu', 'x');
      expect(provider.error, isNotNull);
      provider.clearError();
      expect(provider.error, isNull);
    });

    // 11A.9 Login after register with stored password
    test('login after register works with the registered password', () async {
      await provider.register('User', 'u@x.edu', 'mySecretPw', 'S1');
      await provider.logout();
      final ok = await provider.login('u@x.edu', 'mySecretPw');
      expect(ok, true);
      expect(provider.currentUser!.name, 'User');
    });

    // 11A.10 updateUserEvents adds event id
    test('updateUserEvents adds event to user', () async {
      await provider.login('john@university.edu', 'password123');
      await provider.updateUserEvents('evt99', add: true);
      expect(provider.currentUser!.registeredEventIds, contains('evt99'));
    });

    // 11A.11 updateUserEvents removes event id
    test('updateUserEvents removes event from user', () async {
      await provider.login('john@university.edu', 'password123');
      expect(provider.currentUser!.registeredEventIds, contains('evt1'));
      await provider.updateUserEvents('evt1', add: false);
      expect(
          provider.currentUser!.registeredEventIds, isNot(contains('evt1')));
    });

    // 11A.12 notifyListeners fires on login
    test('notifyListeners fires during login', () async {
      int callCount = 0;
      provider.addListener(() => callCount++);
      await provider.login('john@university.edu', 'password123');
      // At least 2 notifications: loading=true, then loading=false
      expect(callCount, greaterThanOrEqualTo(2));
    });

    // 11A.13 notifyListeners fires on register failure
    test('notifyListeners fires on register failure', () async {
      int callCount = 0;
      provider.addListener(() => callCount++);
      await provider.register(
          'Dup', 'john@university.edu', 'pass123', 'S1');
      expect(callCount, greaterThanOrEqualTo(2));
    });
  });

  // ===================================================================
  //  11-B: EventProvider Tests
  // ===================================================================
  group('EventProvider', () {
    late MockEventService eventService;
    late EventProvider provider;

    setUp(() {
      eventService = MockEventService();
      provider = EventProvider(eventService);
    });

    // 11B.1 Initial state
    test('initial state: empty lists, no selection, not loading', () {
      expect(provider.events, isEmpty);
      expect(provider.filteredEvents, isEmpty);
      expect(provider.registeredEvents, isEmpty);
      expect(provider.selectedEvent, isNull);
      expect(provider.searchQuery, '');
      expect(provider.selectedCategory, 'All');
      expect(provider.isLoading, false);
      expect(provider.error, isNull);
    });

    // 11B.2 loadEvents populates lists
    test('loadEvents populates events and filteredEvents', () async {
      await provider.loadEvents();
      expect(provider.events, isNotEmpty);
      expect(provider.events.length, greaterThanOrEqualTo(10));
      expect(provider.filteredEvents.length, provider.events.length);
      expect(provider.isLoading, false);
    });

    // 11B.3 loadEventById sets selectedEvent
    test('loadEventById sets selectedEvent', () async {
      await provider.loadEventById('evt1');
      expect(provider.selectedEvent, isNotNull);
      expect(provider.selectedEvent!.id, 'evt1');
    });

    // 11B.4 loadEventById uses cache from loaded events
    test('loadEventById uses cache when events already loaded', () async {
      await provider.loadEvents();
      await provider.loadEventById('evt3');
      expect(provider.selectedEvent!.id, 'evt3');
      expect(provider.selectedEvent!.title, 'Annual Tech Symposium 2026');
    });

    // 11B.5 updateSearch filters events
    test('updateSearch filters events by query', () async {
      await provider.loadEvents();
      provider.updateSearch('basketball');
      expect(provider.filteredEvents.length, 1);
      expect(provider.filteredEvents.first.title,
          contains('Basketball'));
      expect(provider.searchQuery, 'basketball');
    });

    // 11B.6 updateCategory filters events
    test('updateCategory filters events by category', () async {
      await provider.loadEvents();
      provider.updateCategory('Sports');
      expect(provider.filteredEvents.every((e) => e.category == 'Sports'),
          true);
      expect(provider.selectedCategory, 'Sports');
    });

    // 11B.7 updateSearch + updateCategory combined
    test('combined search and category filter', () async {
      await provider.loadEvents();
      provider.updateCategory('Academic');
      provider.updateSearch('tech');
      // Only Academic events with "tech" in title/desc/location
      for (final e in provider.filteredEvents) {
        expect(e.category, 'Academic');
      }
      expect(provider.filteredEvents, isNotEmpty);
    });

    // 11B.8 Reset search shows all
    test('clearing search shows all events again', () async {
      await provider.loadEvents();
      final total = provider.filteredEvents.length;
      provider.updateSearch('xyz_nonexistent');
      expect(provider.filteredEvents, isEmpty);
      provider.updateSearch('');
      expect(provider.filteredEvents.length, total);
    });

    // 11B.9 loadRegisteredEvents
    test('loadRegisteredEvents populates registered events list', () async {
      await provider.loadRegisteredEvents('user1');
      expect(provider.registeredEvents, isNotEmpty);
      final ids = provider.registeredEvents.map((e) => e.id).toSet();
      expect(ids, contains('evt1'));
      expect(ids, contains('evt3'));
    });

    // 11B.10 registerForEvent succeeds
    test('registerForEvent returns true and refreshes lists', () async {
      await provider.loadRegisteredEvents('user1');
      final before = provider.registeredEvents.length;

      final result =
          await provider.registerForEvent('user1', 'John Doe', 'evt5');
      expect(result, true);
      expect(provider.registeredEvents.length, before + 1);
      expect(provider.registeredEvents.map((e) => e.id), contains('evt5'));
    });

    // 11B.11 registerForEvent duplicate fails
    test('registerForEvent duplicate returns false with error', () async {
      final result =
          await provider.registerForEvent('user1', 'John Doe', 'evt1');
      expect(result, false);
      expect(provider.error, isNotNull);
    });

    // 11B.12 cancelRegistration succeeds
    test('cancelRegistration returns true and removes event', () async {
      await provider.loadRegisteredEvents('user1');
      expect(provider.registeredEvents.map((e) => e.id), contains('evt1'));

      final result = await provider.cancelRegistration('user1', 'evt1');
      expect(result, true);
      expect(provider.registeredEvents.map((e) => e.id),
          isNot(contains('evt1')));
    });

    // 11B.13 isUserRegistered delegates to service
    test('isUserRegistered returns correct boolean', () {
      expect(provider.isUserRegistered('user1', 'evt1'), true);
      expect(provider.isUserRegistered('user1', 'evt5'), false);
    });

    // 11B.14 clearError
    test('clearError removes error message', () async {
      // Force an error
      await provider.registerForEvent('user1', 'John', 'evt1');
      expect(provider.error, isNotNull);
      provider.clearError();
      expect(provider.error, isNull);
    });

    // 11B.15 notifyListeners fires on loadEvents
    test('notifyListeners fires during loadEvents', () async {
      int callCount = 0;
      provider.addListener(() => callCount++);
      await provider.loadEvents();
      expect(callCount, greaterThanOrEqualTo(2));
    });
  });

  // ===================================================================
  //  11-C: FeedbackProvider Tests
  // ===================================================================
  group('FeedbackProvider', () {
    late MockFeedbackService feedbackService;
    late FeedbackProvider provider;

    setUp(() {
      feedbackService = MockFeedbackService();
      provider = FeedbackProvider(feedbackService);
    });

    // 11C.1 Initial state
    test('initial state: empty list, not submitted, no error', () {
      expect(provider.feedbackList, isEmpty);
      expect(provider.isLoading, false);
      expect(provider.isSubmitted, false);
      expect(provider.error, isNull);
    });

    // 11C.2 loadFeedback populates list
    test('loadFeedback populates feedbackList for event', () async {
      await provider.loadFeedback('evt1');
      expect(provider.feedbackList, isNotEmpty);
      expect(provider.feedbackList.every((f) => f.eventId == 'evt1'), true);
      expect(provider.isLoading, false);
    });

    // 11C.3 loadFeedback for unknown event returns empty
    test('loadFeedback for unknown event gives empty list', () async {
      await provider.loadFeedback('evt_none');
      expect(provider.feedbackList, isEmpty);
    });

    // 11C.4 submitFeedback succeeds
    test('submitFeedback returns true for new entry', () async {
      final ok = await provider.submitFeedback(FeedbackModel(
        eventId: 'evt5',
        userId: 'user1',
        userName: 'John',
        rating: 4,
        comment: 'Great career fair with many opportunities!',
      ));
      expect(ok, true);
      expect(provider.isSubmitted, true);
      expect(provider.error, isNull);
    });

    // 11C.5 submitFeedback duplicate fails
    test('submitFeedback returns false on duplicate', () async {
      final ok = await provider.submitFeedback(FeedbackModel(
        eventId: 'evt1',
        userId: 'user1',
        userName: 'John',
        rating: 3,
        comment: 'Trying again...',
      ));
      expect(ok, false);
      expect(provider.error, isNotNull);
      expect(provider.error, contains('already submitted'));
    });

    // 11C.6 hasUserSubmitted
    test('hasUserSubmitted returns correct status', () {
      expect(provider.hasUserSubmitted('user1', 'evt1'), true);
      expect(provider.hasUserSubmitted('user1', 'evt5'), false);
    });

    // 11C.7 resetState clears everything
    test('resetState clears submission state', () async {
      await provider.submitFeedback(FeedbackModel(
        eventId: 'evt5',
        userId: 'user1',
        userName: 'John',
        rating: 5,
        comment: 'Amazing event!',
      ));
      expect(provider.isSubmitted, true);

      provider.resetState();
      expect(provider.isSubmitted, false);
      expect(provider.error, isNull);
      expect(provider.feedbackList, isEmpty);
    });

    // 11C.8 clearError
    test('clearError removes error without affecting other state', () async {
      await provider.submitFeedback(FeedbackModel(
        eventId: 'evt1',
        userId: 'user1',
        userName: 'John',
        rating: 1,
        comment: 'duplicate',
      ));
      expect(provider.error, isNotNull);
      provider.clearError();
      expect(provider.error, isNull);
    });

    // 11C.9 notifyListeners fires on submitFeedback
    test('notifyListeners fires during submitFeedback', () async {
      int callCount = 0;
      provider.addListener(() => callCount++);
      await provider.submitFeedback(FeedbackModel(
        eventId: 'evt9',
        userId: 'user1',
        userName: 'John',
        rating: 5,
        comment: 'Very relaxing wellness session!',
      ));
      expect(callCount, greaterThanOrEqualTo(2));
    });

    // 11C.10 Submitted feedback then loadFeedback shows it
    test('feedback is retrievable after submission', () async {
      await provider.submitFeedback(FeedbackModel(
        eventId: 'evt7',
        userId: 'user_new',
        userName: 'New User',
        rating: 4,
        comment: 'Spring Music Festival was a blast!',
      ));

      provider.resetState();
      await provider.loadFeedback('evt7');
      expect(provider.feedbackList.any((f) => f.userId == 'user_new'), true);
    });
  });
}
