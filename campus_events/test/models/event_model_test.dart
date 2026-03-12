import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/event.dart';

/// ============================================================
/// TEST PART 1: Event Model Tests
/// ============================================================
/// Tests Event data class: defaults, computed properties, copyWith,
/// toMap/fromMap serialization, equality, hashCode, toString.

void main() {
  group('Event Model', () {
    // 1.1 Default values
    test('default constructor sets correct initial values', () {
      const event = Event();
      expect(event.id, '');
      expect(event.title, '');
      expect(event.description, '');
      expect(event.date, '');
      expect(event.time, '');
      expect(event.location, '');
      expect(event.category, 'Academic');
      expect(event.capacity, 0);
      expect(event.registeredCount, 0);
      expect(event.organizerName, '');
      expect(event.isActive, true);
    });

    // 1.2 Custom values
    test('constructor with all fields', () {
      const event = Event(
        id: 'e1',
        title: 'Test Event',
        description: 'A test event',
        date: '2026-03-15',
        time: '09:00',
        location: 'Room 101',
        category: 'Workshop',
        capacity: 100,
        registeredCount: 50,
        organizerName: 'Test Org',
        isActive: false,
      );
      expect(event.id, 'e1');
      expect(event.title, 'Test Event');
      expect(event.description, 'A test event');
      expect(event.date, '2026-03-15');
      expect(event.time, '09:00');
      expect(event.location, 'Room 101');
      expect(event.category, 'Workshop');
      expect(event.capacity, 100);
      expect(event.registeredCount, 50);
      expect(event.organizerName, 'Test Org');
      expect(event.isActive, false);
    });

    // 1.3 availableSpots computed property
    test('availableSpots returns correct value', () {
      const event = Event(capacity: 100, registeredCount: 60);
      expect(event.availableSpots, 40);
    });

    // 1.4 availableSpots never goes negative
    test('availableSpots clamps to zero when over capacity', () {
      const event = Event(capacity: 50, registeredCount: 55);
      expect(event.availableSpots, 0);
    });

    // 1.5 availableSpots is zero when at capacity
    test('availableSpots is zero when at capacity', () {
      const event = Event(capacity: 100, registeredCount: 100);
      expect(event.availableSpots, 0);
    });

    // 1.6 availableSpots equals capacity when empty
    test('availableSpots equals capacity when no registrations', () {
      const event = Event(capacity: 200, registeredCount: 0);
      expect(event.availableSpots, 200);
    });

    // 1.7 isFull when at capacity
    test('isFull returns true when registeredCount equals capacity', () {
      const event = Event(capacity: 50, registeredCount: 50);
      expect(event.isFull, true);
    });

    // 1.8 isFull when over capacity
    test('isFull returns true when over capacity', () {
      const event = Event(capacity: 30, registeredCount: 35);
      expect(event.isFull, true);
    });

    // 1.9 Not full
    test('isFull returns false when spots available', () {
      const event = Event(capacity: 100, registeredCount: 50);
      expect(event.isFull, false);
    });

    // 1.10 isFull when capacity and registeredCount are both zero
    test('isFull returns true when capacity is 0', () {
      const event = Event(capacity: 0, registeredCount: 0);
      expect(event.isFull, true);
    });

    // 1.11 copyWith changes selected fields only
    test('copyWith creates modified copy', () {
      const original = Event(id: 'e1', title: 'Original', capacity: 50);
      final copy = original.copyWith(title: 'Modified', capacity: 200);
      expect(copy.id, 'e1');
      expect(copy.title, 'Modified');
      expect(copy.capacity, 200);
    });

    // 1.12 copyWith with no arguments returns equivalent
    test('copyWith with no changes returns equal event', () {
      const original = Event(id: 'e1', title: 'Test', capacity: 100);
      final copy = original.copyWith();
      expect(copy, equals(original));
    });

    // 1.13 toMap serializes all fields
    test('toMap serializes all fields', () {
      const event = Event(
        id: 'e1',
        title: 'Test',
        description: 'Desc',
        date: '2026-01-01',
        time: '10:00',
        location: 'Room',
        category: 'Sports',
        capacity: 50,
        registeredCount: 10,
        organizerName: 'Org',
        isActive: true,
      );
      final map = event.toMap();
      expect(map['title'], 'Test');
      expect(map['description'], 'Desc');
      expect(map['date'], '2026-01-01');
      expect(map['time'], '10:00');
      expect(map['location'], 'Room');
      expect(map['category'], 'Sports');
      expect(map['capacity'], 50);
      expect(map['registeredCount'], 10);
      expect(map['organizerName'], 'Org');
      expect(map['isActive'], true);
      // id is not included in toMap (Firestore doc ID is separate)
      expect(map.containsKey('id'), false);
    });

    // 1.14 fromMap deserializes correctly
    test('fromMap deserializes correctly', () {
      final map = {
        'title': 'Mapped Event',
        'description': 'From map',
        'date': '2026-06-01',
        'time': '14:00',
        'location': 'Hall A',
        'category': 'Cultural',
        'capacity': 200,
        'registeredCount': 100,
        'organizerName': 'Club',
        'isActive': true,
      };
      final event = Event.fromMap(map, 'doc1');
      expect(event.id, 'doc1');
      expect(event.title, 'Mapped Event');
      expect(event.capacity, 200);
      expect(event.availableSpots, 100);
    });

    // 1.15 fromMap with missing fields uses defaults
    test('fromMap with empty map uses defaults', () {
      final event = Event.fromMap({});
      expect(event.id, '');
      expect(event.title, '');
      expect(event.category, 'Academic');
      expect(event.capacity, 0);
      expect(event.isActive, true);
    });

    // 1.16 toMap → fromMap round-trip preserves data
    test('toMap → fromMap round-trip', () {
      const original = Event(
        id: 'e1',
        title: 'Round Trip',
        description: 'Test',
        date: '2026-01-01',
        time: '12:00',
        location: 'Lab',
        category: 'Workshop',
        capacity: 75,
        registeredCount: 25,
        organizerName: 'Dept',
        isActive: true,
      );
      final roundTrip = Event.fromMap(original.toMap(), 'e1');
      expect(roundTrip, equals(original));
    });

    // 1.17 Equality
    test('two events with same fields are equal', () {
      const a = Event(id: 'e1', title: 'Same', capacity: 10);
      const b = Event(id: 'e1', title: 'Same', capacity: 10);
      expect(a, equals(b));
    });

    // 1.18 Inequality
    test('two events with different fields are not equal', () {
      const a = Event(id: 'e1', title: 'Event A');
      const b = Event(id: 'e2', title: 'Event B');
      expect(a, isNot(equals(b)));
    });

    // 1.19 hashCode consistency
    test('equal events have same hashCode', () {
      const a = Event(id: 'e1', title: 'Same');
      const b = Event(id: 'e1', title: 'Same');
      expect(a.hashCode, equals(b.hashCode));
    });

    // 1.20 toString contains key info
    test('toString contains id and title', () {
      const event = Event(id: 'e1', title: 'Test Event', date: '2026-01-01');
      final str = event.toString();
      expect(str, contains('e1'));
      expect(str, contains('Test Event'));
    });
  });
}
