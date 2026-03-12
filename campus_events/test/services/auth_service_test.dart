import 'package:flutter_test/flutter_test.dart';
import 'package:campus_events/services/mock/mock_auth_service.dart';

/// ============================================================
/// TEST PART 7: Auth Service Tests
/// ============================================================
/// Tests MockAuthService: login, logout, register, password validation,
/// user events, and login-after-register flow.
/// Each test creates a fresh service instance for isolation.

void main() {
  group('AuthService', () {
    late MockAuthService service;

    setUp(() {
      service = MockAuthService();
    });

    // 5.1 Initial state
    test('initial state is not logged in', () {
      expect(service.isLoggedIn, false);
      expect(service.currentUser, isNull);
    });

    // 5.2 Login with valid credentials
    test('login with valid email and password succeeds', () async {
      final user = await service.login('john@university.edu', 'password123');
      expect(user.name, 'John Doe');
      expect(service.isLoggedIn, true);
    });

    // 5.3 Login with unknown email fails
    test('login with unknown email throws', () async {
      expect(
        () => service.login('unknown@university.edu', 'password123'),
        throwsA(isA<Exception>()),
      );
    });

    // 5.4 Login with short password fails
    test('login with short password throws', () async {
      expect(
        () => service.login('john@university.edu', 'abc'),
        throwsA(isA<Exception>()),
      );
    });

    // 5.5 Login sets currentUser
    test('login sets currentUser correctly', () async {
      await service.login('john@university.edu', 'password123');
      expect(service.currentUser, isNotNull);
      expect(service.currentUser!.email, 'john@university.edu');
      expect(service.currentUser!.uid, 'user1');
    });

    // 5.6 Logout clears user
    test('logout clears current user', () async {
      await service.login('john@university.edu', 'password123');
      expect(service.isLoggedIn, true);
      await service.logout();
      expect(service.isLoggedIn, false);
      expect(service.currentUser, isNull);
    });

    // 5.7 Register succeeds
    test('register with new email succeeds', () async {
      final user = await service.register(
          'New User', 'new@university.edu', 'password123', 'STU999');
      expect(user.name, 'New User');
      expect(service.isLoggedIn, true);
    });

    // 5.8 Register with duplicate email fails
    test('register with existing email throws', () async {
      expect(
        () => service.register(
            'Dup', 'john@university.edu', 'password123', 'STU999'),
        throwsA(isA<Exception>().having(
            (e) => e.toString(), 'message', contains('already registered'))),
      );
    });

    // 5.9 updateUserEvents adds event
    test('updateUserEvents adds event to current user', () async {
      await service.login('john@university.edu', 'password123');
      final before = service.currentUser!.registeredEventIds.length;
      await service.updateUserEvents('evt99', add: true);
      expect(service.currentUser!.registeredEventIds, contains('evt99'));
      expect(service.currentUser!.registeredEventIds.length, before + 1);
    });

    // 5.10 updateUserEvents removes event
    test('updateUserEvents removes event from current user', () async {
      await service.login('john@university.edu', 'password123');
      expect(service.currentUser!.registeredEventIds, contains('evt1'));
      await service.updateUserEvents('evt1', add: false);
      expect(service.currentUser!.registeredEventIds, isNot(contains('evt1')));
    });

    // 5.11 updateUserEvents does nothing when not logged in
    test('updateUserEvents does nothing when not logged in', () async {
      expect(service.currentUser, isNull);
      await service.updateUserEvents('evt1', add: true); // Should not throw
      expect(service.currentUser, isNull);
    });

    // 5.12 Login with second user
    test('login with second user works', () async {
      final user = await service.login('jane@university.edu', 'password123');
      expect(user.name, 'Jane Smith');
      expect(user.uid, 'user2');
    });

    // 5.13 Login after register with same credentials succeeds
    test('login after register with same credentials succeeds', () async {
      // Register a new user
      await service.register('New User', 'new@uni.edu', 'mypass123', 'STU999');
      expect(service.isLoggedIn, true);

      // Logout
      await service.logout();
      expect(service.isLoggedIn, false);

      // Login with same credentials
      final user = await service.login('new@uni.edu', 'mypass123');
      expect(user.name, 'New User');
      expect(user.email, 'new@uni.edu');
      expect(service.isLoggedIn, true);
    });

    // 5.14 Login after register with wrong password fails
    test('login after register with wrong password fails', () async {
      await service.register('Alice', 'alice@uni.edu', 'secret99', 'STU333');
      await service.logout();

      expect(
        () => service.login('alice@uni.edu', 'wrongpassword'),
        throwsA(isA<Exception>()),
      );
    });

    // 5.15 Login with empty email throws
    test('login with empty email throws', () async {
      expect(
        () => service.login('', 'password123'),
        throwsA(isA<Exception>()),
      );
    });

    // 5.16 Register auto-logs in user
    test('register automatically logs in the user', () async {
      expect(service.isLoggedIn, false);
      await service.register('Bob', 'bob@uni.edu', 'pass1234', 'STU444');
      expect(service.isLoggedIn, true);
      expect(service.currentUser!.name, 'Bob');
    });

    // 5.17 authStateChanges emits on login/logout
    test('authStateChanges stream emits on login and logout', () async {
      final events = <String>[];
      service.authStateChanges.listen((user) {
        events.add(user == null ? 'logout' : user.email);
      });

      await service.login('john@university.edu', 'password123');
      await service.logout();

      // Give stream time to propagate
      await Future.delayed(Duration.zero);
      expect(events, contains('john@university.edu'));
      expect(events, contains('logout'));
    });

    // 5.18 Multiple register + login cycles
    test('register multiple users then login each', () async {
      await service.register('User A', 'a@uni.edu', 'passA12', 'S1');
      await service.logout();
      await service.register('User B', 'b@uni.edu', 'passB34', 'S2');
      await service.logout();

      final userA = await service.login('a@uni.edu', 'passA12');
      expect(userA.name, 'User A');
      await service.logout();

      final userB = await service.login('b@uni.edu', 'passB34');
      expect(userB.name, 'User B');
    });
  });
}
