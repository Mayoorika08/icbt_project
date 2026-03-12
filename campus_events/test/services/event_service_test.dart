import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/services/mock/mock_event_service.dart';

/// ============================================================
/// TEST PART 8: Event Service Tests
/// ============================================================
/// Tests MockEventService CRUD and RSVP operations.

void main() {
  group('EventService', () {
    late MockEventService service;

    setUp(() {
      service = MockEventService();
    });

    // 6.1 getAllEvents returns non-empty
    test('getAllEvents returns list of active events', () async {
      final events = await service.getAllEvents();
      expect(events, isNotEmpty);
      expect(events.every((e) => e.isActive), true);
    });

    // 6.2 getAllEvents returns at least 10
    test('getAllEvents returns at least 10 events', () async {
      final events = await service.getAllEvents();
      expect(events.length, greaterThanOrEqualTo(10));
    });

    // 6.3 getEventById returns correct event
    test('getEventById returns correct event', () async {
      final event = await service.getEventById('evt3');
      expect(event.id, 'evt3');
      expect(event.title, 'Annual Tech Symposium 2026');
    });

    // 6.4 getEventById fails for invalid ID
    test('getEventById throws for non-existent ID', () async {
      expect(
        () => service.getEventById('non_existent'),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('not found'))),
      );
    });

    // 6.5 isUserRegistered returns true for pre-registered
    test('isUserRegistered returns true for existing registration', () {
      expect(service.isUserRegistered('user1', 'evt1'), true);
      expect(service.isUserRegistered('user1', 'evt3'), true);
    });

    // 6.6 isUserRegistered returns false for non-registered
    test('isUserRegistered returns false for non-registered', () {
      expect(service.isUserRegistered('user1', 'evt5'), false);
    });

    // 6.7 getRegisteredEvents returns events for user
    test('getRegisteredEvents for user1 includes evt1 and evt3', () async {
      final events = await service.getRegisteredEvents('user1');
      final ids = events.map((e) => e.id).toList();
      expect(ids, contains('evt1'));
      expect(ids, contains('evt3'));
    });

    // 6.8 getRegisteredEvents returns empty for unknown user
    test('getRegisteredEvents returns empty for unknown user', () async {
      final events = await service.getRegisteredEvents('unknown');
      expect(events, isEmpty);
    });

    // 6.9 registerForEvent prevents double registration
    test('registerForEvent throws on double registration', () async {
      expect(
        () => service.registerForEvent('user1', 'John Doe', 'evt1'),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('already registered'))),
      );
    });

    // 6.10 registerForEvent fails for non-existent event
    test('registerForEvent throws for non-existent event', () async {
      expect(
        () => service.registerForEvent('user1', 'John', 'fake_event'),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('not found'))),
      );
    });

    // 6.11 cancelRegistration fails when no reg exists
    test('cancelRegistration throws when no registration', () async {
      expect(
        () => service.cancelRegistration('user1', 'evt5'),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('No registration found'))),
      );
    });

    // 6.12 Events have various categories
    test('mock events span multiple categories', () async {
      final events = await service.getAllEvents();
      final cats = events.map((e) => e.category).toSet();
      expect(cats, contains('Academic'));
      expect(cats, contains('Sports'));
      expect(cats, contains('Cultural'));
      expect(cats, contains('Workshop'));
    });

    // ── New: Registration ↔ Registered Events Integration ──

    // 6.13 Register for event makes it appear in registered events
    test('registerForEvent adds event to getRegisteredEvents', () async {
      // user1 is NOT registered for evt5 initially
      expect(service.isUserRegistered('user1', 'evt5'), false);
      final beforeList = await service.getRegisteredEvents('user1');
      final beforeIds = beforeList.map((e) => e.id).toSet();
      expect(beforeIds, isNot(contains('evt5')));

      // Register
      await service.registerForEvent('user1', 'John Doe', 'evt5');

      // Now it should appear
      expect(service.isUserRegistered('user1', 'evt5'), true);
      final afterList = await service.getRegisteredEvents('user1');
      final afterIds = afterList.map((e) => e.id).toSet();
      expect(afterIds, contains('evt5'));
      expect(afterList.length, beforeList.length + 1);
    });

    // 6.14 Cancel registration removes event from registered events
    test('cancelRegistration removes event from getRegisteredEvents', () async {
      // user1 is registered for evt1 initially
      expect(service.isUserRegistered('user1', 'evt1'), true);
      final before = await service.getRegisteredEvents('user1');
      expect(before.map((e) => e.id), contains('evt1'));

      // Cancel
      await service.cancelRegistration('user1', 'evt1');

      // Now it should be gone
      expect(service.isUserRegistered('user1', 'evt1'), false);
      final after = await service.getRegisteredEvents('user1');
      expect(after.map((e) => e.id), isNot(contains('evt1')));
      expect(after.length, before.length - 1);
    });

    // 6.15 Register increments registeredCount
    test('registerForEvent increments event registeredCount', () async {
      final before = await service.getEventById('evt9');
      final beforeCount = before.registeredCount;

      await service.registerForEvent('user_new', 'New Guy', 'evt9');

      final after = await service.getEventById('evt9');
      expect(after.registeredCount, beforeCount + 1);
    });

    // 6.16 Cancel decrements registeredCount
    test('cancelRegistration decrements event registeredCount', () async {
      final before = await service.getEventById('evt3');
      final beforeCount = before.registeredCount;

      await service.cancelRegistration('user1', 'evt3');

      final after = await service.getEventById('evt3');
      expect(after.registeredCount, beforeCount - 1);
    });

    // 6.17 Registered events are empty for user with no registrations
    test('getRegisteredEvents empty after all cancellations', () async {
      // user2 has 1 registration (evt2)
      expect(service.isUserRegistered('user2', 'evt2'), true);
      await service.cancelRegistration('user2', 'evt2');

      final events = await service.getRegisteredEvents('user2');
      expect(events, isEmpty);
    });

    // 6.18 Multiple registrations for same user all show up
    test('multiple registrations all appear in getRegisteredEvents', () async {
      await service.registerForEvent('user2', 'Jane Smith', 'evt4');
      await service.registerForEvent('user2', 'Jane Smith', 'evt5');

      final events = await service.getRegisteredEvents('user2');
      final ids = events.map((e) => e.id).toSet();
      // user2 already had evt2, plus evt4 and evt5
      expect(ids, contains('evt2'));
      expect(ids, contains('evt4'));
      expect(ids, contains('evt5'));
      expect(events.length, greaterThanOrEqualTo(3));
    });
  });
}
