import 'dart:async';
import '../models/app_user.dart';

/// Abstract authentication service interface.
/// Implemented by FirebaseAuthService (production) and MockAuthService (testing).
abstract class AuthService {
  /// Currently authenticated user, or null.
  AppUser? get currentUser;

  /// Whether a user is currently signed in.
  bool get isLoggedIn;

  /// Stream of auth state changes for reactive UI updates.
  Stream<AppUser?> get authStateChanges;

  /// Authenticates with email and password. Throws on failure.
  Future<AppUser> login(String email, String password);

  /// Creates a new account. Throws on failure.
  Future<AppUser> register(
      String name, String email, String password, String studentId);

  /// Signs out the current user.
  Future<void> logout();

  /// Adds or removes an event ID from the current user's registered events.
  Future<void> updateUserEvents(String eventId, {required bool add});
}
