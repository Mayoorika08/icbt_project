import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/models/app_user.dart';
import 'package:campus_events/models/rsvp.dart';

/// ============================================================
/// TEST PART 2: User & Rsvp Model Tests
/// ============================================================
/// Tests AppUser and Rsvp data classes: defaults, copyWith,
/// toMap/fromMap serialization, equality, hashCode, toString.

void main() {
  group('AppUser Model', () {
    // 2.1 Default values
    test('default constructor sets empty values', () {
      const user = AppUser();
      expect(user.uid, '');
      expect(user.name, '');
      expect(user.email, '');
      expect(user.studentId, '');
      expect(user.registeredEventIds, isEmpty);
    });

    // 2.2 All fields
    test('constructor with all fields', () {
      const user = AppUser(
        uid: 'u1',
        name: 'Alice',
        email: 'alice@test.com',
        studentId: 'STU100',
        registeredEventIds: ['evt1', 'evt2'],
      );
      expect(user.uid, 'u1');
      expect(user.name, 'Alice');
      expect(user.email, 'alice@test.com');
      expect(user.studentId, 'STU100');
      expect(user.registeredEventIds.length, 2);
      expect(user.registeredEventIds, contains('evt1'));
    });

    // 2.3 copyWith modifies selected fields
    test('copyWith modifies selected fields', () {
      const user = AppUser(uid: 'u1', name: 'Alice');
      final copy = user.copyWith(name: 'Bob', studentId: 'STU200');
      expect(copy.uid, 'u1');
      expect(copy.name, 'Bob');
      expect(copy.studentId, 'STU200');
    });

    // 2.4 copyWith with no args returns equal user
    test('copyWith with no args returns equal user', () {
      const user = AppUser(uid: 'u1', name: 'Alice', email: 'a@b.com');
      final copy = user.copyWith();
      expect(copy, equals(user));
    });

    // 2.5 copyWith registeredEventIds
    test('copyWith updates registeredEventIds', () {
      const user = AppUser(registeredEventIds: ['e1']);
      final copy = user.copyWith(registeredEventIds: ['e1', 'e2', 'e3']);
      expect(copy.registeredEventIds.length, 3);
    });

    // 2.6 toMap serializes correctly
    test('toMap serializes correctly', () {
      const user = AppUser(uid: 'u1', name: 'Alice', email: 'a@b.com',
          studentId: 'STU1', registeredEventIds: ['e1']);
      final map = user.toMap();
      expect(map['name'], 'Alice');
      expect(map['email'], 'a@b.com');
      expect(map['studentId'], 'STU1');
      expect(map['registeredEventIds'], ['e1']);
      // uid not in toMap (Firestore doc ID)
      expect(map.containsKey('uid'), false);
    });

    // 2.7 fromMap deserializes correctly
    test('fromMap deserializes correctly', () {
      final map = {
        'name': 'Test User',
        'email': 'test@test.com',
        'studentId': 'S1',
        'registeredEventIds': ['e1', 'e2'],
      };
      final user = AppUser.fromMap(map, 'uid1');
      expect(user.uid, 'uid1');
      expect(user.name, 'Test User');
      expect(user.email, 'test@test.com');
      expect(user.registeredEventIds.length, 2);
    });

    // 2.8 fromMap with missing fields uses defaults
    test('fromMap with empty map uses defaults', () {
      final user = AppUser.fromMap({});
      expect(user.uid, '');
      expect(user.name, '');
      expect(user.registeredEventIds, isEmpty);
    });

    // 2.9 toMap → fromMap round-trip
    test('toMap → fromMap round-trip preserves data', () {
      const original = AppUser(
        uid: 'u1',
        name: 'Alice',
        email: 'alice@test.com',
        studentId: 'STU100',
      );
      final roundTrip = AppUser.fromMap(original.toMap(), 'u1');
      expect(roundTrip, equals(original));
    });

    // 2.10 Equality
    test('two users with same fields are equal', () {
      const a = AppUser(uid: 'u1', name: 'Test', email: 'e@e.com');
      const b = AppUser(uid: 'u1', name: 'Test', email: 'e@e.com');
      expect(a, equals(b));
    });

    // 2.11 Inequality
    test('two users with different uid are not equal', () {
      const a = AppUser(uid: 'u1', name: 'Test');
      const b = AppUser(uid: 'u2', name: 'Test');
      expect(a, isNot(equals(b)));
    });

    // 2.12 hashCode
    test('equal users have same hashCode', () {
      const a = AppUser(uid: 'u1', name: 'A');
      const b = AppUser(uid: 'u1', name: 'A');
      expect(a.hashCode, equals(b.hashCode));
    });

    // 2.13 toString
    test('toString contains key info', () {
      const user = AppUser(uid: 'u1', name: 'Alice', email: 'a@b.com');
      final str = user.toString();
      expect(str, contains('u1'));
      expect(str, contains('Alice'));
    });
  });

  group('Rsvp Model', () {
    // 2.14 Default values
    test('default constructor sets correct initial values', () {
      const rsvp = Rsvp();
      expect(rsvp.id, '');
      expect(rsvp.userId, '');
      expect(rsvp.eventId, '');
      expect(rsvp.userName, '');
      expect(rsvp.eventTitle, '');
      expect(rsvp.timestamp, 0);
      expect(rsvp.status, RsvpStatus.confirmed);
    });

    // 2.15 All fields
    test('constructor with all fields', () {
      const rsvp = Rsvp(
        id: 'r1',
        userId: 'u1',
        eventId: 'e1',
        userName: 'Alice',
        eventTitle: 'Workshop',
        timestamp: 1000000,
        status: RsvpStatus.cancelled,
      );
      expect(rsvp.id, 'r1');
      expect(rsvp.userId, 'u1');
      expect(rsvp.eventId, 'e1');
      expect(rsvp.userName, 'Alice');
      expect(rsvp.eventTitle, 'Workshop');
      expect(rsvp.timestamp, 1000000);
      expect(rsvp.status, RsvpStatus.cancelled);
    });

    // 2.16 RsvpStatus enum values
    test('RsvpStatus has three values', () {
      expect(RsvpStatus.values.length, 3);
      expect(RsvpStatus.values, contains(RsvpStatus.confirmed));
      expect(RsvpStatus.values, contains(RsvpStatus.cancelled));
      expect(RsvpStatus.values, contains(RsvpStatus.waitlisted));
    });

    // 2.17 copyWith changes status
    test('copyWith changes status', () {
      const rsvp = Rsvp(id: 'r1', status: RsvpStatus.confirmed);
      final cancelled = rsvp.copyWith(status: RsvpStatus.cancelled);
      expect(cancelled.id, 'r1');
      expect(cancelled.status, RsvpStatus.cancelled);
    });

    // 2.18 copyWith no args returns equal
    test('copyWith with no args returns equal rsvp', () {
      const rsvp = Rsvp(id: 'r1', userId: 'u1', eventId: 'e1');
      final copy = rsvp.copyWith();
      expect(copy, equals(rsvp));
    });

    // 2.19 toMap serializes status as string
    test('toMap serializes all fields including status as string', () {
      const rsvp = Rsvp(
        id: 'r1',
        userId: 'u1',
        eventId: 'e1',
        userName: 'Test',
        eventTitle: 'Event',
        timestamp: 12345,
        status: RsvpStatus.waitlisted,
      );
      final map = rsvp.toMap();
      expect(map['userId'], 'u1');
      expect(map['eventId'], 'e1');
      expect(map['userName'], 'Test');
      expect(map['eventTitle'], 'Event');
      expect(map['timestamp'], 12345);
      expect(map['status'], 'waitlisted');
    });

    // 2.20 fromMap deserializes status correctly
    test('fromMap deserializes all fields correctly', () {
      final map = {
        'userId': 'u1',
        'eventId': 'e1',
        'userName': 'Test',
        'eventTitle': 'Evt',
        'timestamp': 1234,
        'status': 'cancelled',
      };
      final rsvp = Rsvp.fromMap(map, 'rsvp1');
      expect(rsvp.id, 'rsvp1');
      expect(rsvp.userId, 'u1');
      expect(rsvp.status, RsvpStatus.cancelled);
    });

    // 2.21 fromMap with unknown status defaults to confirmed
    test('fromMap defaults unknown status to confirmed', () {
      final rsvp = Rsvp.fromMap({'status': 'unknown'});
      expect(rsvp.status, RsvpStatus.confirmed);
    });

    // 2.22 toMap → fromMap round-trip
    test('toMap → fromMap round-trip preserves data', () {
      const original = Rsvp(
        id: 'r1',
        userId: 'u1',
        eventId: 'e1',
        userName: 'Test',
        eventTitle: 'Event',
        timestamp: 999,
        status: RsvpStatus.confirmed,
      );
      final roundTrip = Rsvp.fromMap(original.toMap(), 'r1');
      expect(roundTrip, equals(original));
    });

    // 2.23 Equality
    test('equal rsvps are equal', () {
      const a = Rsvp(id: 'r1', userId: 'u1', eventId: 'e1');
      const b = Rsvp(id: 'r1', userId: 'u1', eventId: 'e1');
      expect(a, equals(b));
    });

    // 2.24 Inequality
    test('rsvps with different status are not equal', () {
      const a = Rsvp(id: 'r1', status: RsvpStatus.confirmed);
      const b = Rsvp(id: 'r1', status: RsvpStatus.cancelled);
      expect(a, isNot(equals(b)));
    });

    // 2.25 toString
    test('toString contains key info', () {
      const rsvp = Rsvp(id: 'r1', userId: 'u1', eventId: 'e1');
      final str = rsvp.toString();
      expect(str, contains('r1'));
      expect(str, contains('u1'));
    });
  });
}
