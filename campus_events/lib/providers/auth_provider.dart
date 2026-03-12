import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

/// State management for authentication.
/// Wraps AuthService and exposes reactive state via ChangeNotifier.
/// UI widgets use `Consumer<AuthProvider>` to rebuild when auth state changes.
/// Handles loading state and error messages for login/register flows.
/// Subscribes to authStateChanges to persist session across app restarts.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  StreamSubscription<AppUser?>? _authSubscription;

  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  AuthProvider(this._authService) {
    _listenToAuthChanges();
  }

  /// Subscribe to auth state changes to keep currentUser in sync.
  /// Handles: app restart with persisted Firebase session, login, register, logout.
  void _listenToAuthChanges() {
    _authSubscription = _authService.authStateChanges.listen(
      (user) {
        _isInitialized = true;
        notifyListeners();
      },
      onError: (error) {
        _isInitialized = true;
        notifyListeners();
      },
    );
  }

  AppUser? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

  /// Login with email and password. Returns true on success.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.login(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register a new account. Returns true on success.
  Future<bool> register(
      String name, String email, String password, String studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.register(name, email, password, studentId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout the current user.
  Future<void> logout() async {
    await _authService.logout();
    notifyListeners();
  }

  /// Update user's registered events.
  Future<void> updateUserEvents(String eventId, {required bool add}) async {
    await _authService.updateUserEvents(eventId, add: add);
    notifyListeners();
  }

  /// Clear any existing error message.
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
