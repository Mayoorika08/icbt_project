import 'dart:async';
import '../../models/app_user.dart';
import '../auth_service.dart';

/// Mock implementation of AuthService for testing and development.
/// Uses in-memory data — mirrors the Kotlin mock repository.
class MockAuthService implements AuthService {
  final List<AppUser> _mockUsers = [
    AppUser(
      uid: 'user1',
      name: 'John Doe',
      email: 'john@university.edu',
      studentId: 'STU001',
      registeredEventIds: ['evt1', 'evt3'],
    ),
    AppUser(
      uid: 'user2',
      name: 'Jane Smith',
      email: 'jane@university.edu',
      studentId: 'STU002',
      registeredEventIds: ['evt2'],
    ),
  ];

  /// Stores passwords for registered users (email → password).
  final Map<String, String> _passwords = {
    'john@university.edu': 'password123',
    'jane@university.edu': 'password123',
  };

  AppUser? _currentUser;
  final _authController = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _currentUser;

  @override
  bool get isLoggedIn => _currentUser != null;

  @override
  Stream<AppUser?> get authStateChanges => _authController.stream;

  @override
  Future<AppUser> login(String email, String password) async {
    if (email.trim().isEmpty) throw Exception('Invalid email or password');
    if (password.length < 6) throw Exception('Invalid email or password');

    final user = _mockUsers.cast<AppUser?>().firstWhere(
          (u) => u!.email == email,
          orElse: () => null,
        );
    if (user == null) throw Exception('Invalid email or password');

    // Validate password
    final storedPassword = _passwords[email];
    if (storedPassword == null || storedPassword != password) {
      throw Exception('Invalid email or password');
    }

    _currentUser = user;
    _authController.add(user);
    return user;
  }

  @override
  Future<AppUser> register(
      String name, String email, String password, String studentId) async {
    if (_mockUsers.any((u) => u.email == email)) {
      throw Exception('Email already registered');
    }

    final newUser = AppUser(
      uid: 'user${_mockUsers.length + 1}',
      name: name,
      email: email,
      studentId: studentId,
    );
    _mockUsers.add(newUser);
    _passwords[email] = password; // Store password for future login
    _currentUser = newUser;
    _authController.add(newUser);
    return newUser;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    _authController.add(null);
  }

  @override
  Future<void> updateUserEvents(String eventId, {required bool add}) async {
    if (_currentUser == null) return;

    final updatedIds = add
        ? [..._currentUser!.registeredEventIds, eventId]
        : _currentUser!.registeredEventIds
            .where((id) => id != eventId)
            .toList();

    _currentUser = _currentUser!.copyWith(registeredEventIds: updatedIds);

    // Also update in mock database
    final idx = _mockUsers.indexWhere((u) => u.uid == _currentUser!.uid);
    if (idx >= 0) {
      _mockUsers[idx] = _currentUser!;
    }
    _authController.add(_currentUser);
  }
}
