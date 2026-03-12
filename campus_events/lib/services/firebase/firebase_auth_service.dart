import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/app_user.dart';
import '../auth_service.dart';

/// Production Firebase Auth implementation.
/// Uses FirebaseAuth for authentication and Firestore for user profile data.
/// User documents are stored in the "users" collection, keyed by UID.
class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AppUser? _currentUser;

  /// Returns the currently cached authenticated user.
  @override
  AppUser? get currentUser => _currentUser;

  /// Whether a user session is active.
  @override
  bool get isLoggedIn => _auth.currentUser != null && _currentUser != null;

  /// Stream that emits AppUser on auth state changes.
  /// Maps Firebase User objects to AppUser by fetching Firestore profile.
  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }
      // Fetch full user profile from Firestore "users" collection
      _currentUser = await _fetchUserProfile(firebaseUser.uid);
      return _currentUser;
    });
  }

  /// Authenticates with email and password via Firebase Auth.
  /// On success, fetches the user profile from Firestore.
  @override
  Future<AppUser> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      _currentUser = await _fetchUserProfile(uid);
      return _currentUser!;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } on FirebaseException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      // Parse error string for known Firebase error codes
      final msg = e.toString().toLowerCase();
      if (msg.contains('invalid-credential') || msg.contains('wrong-password') || msg.contains('user-not-found')) {
        throw Exception('Invalid email or password');
      }
      throw Exception('Authentication failed. Please try again');
    }
  }

  /// Creates a new account with Firebase Auth and stores profile in Firestore.
  @override
  Future<AppUser> register(
      String name, String email, String password, String studentId) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;

      // Build user profile and save to Firestore "users" collection
      final newUser = AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        studentId: studentId.trim(),
      );
      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      _currentUser = newUser;
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } on FirebaseException catch (e) {
      throw Exception(_mapAuthError(e.code));
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('email-already-in-use')) {
        throw Exception('Email already registered');
      }
      throw Exception('Registration failed. Please try again');
    }
  }

  /// Signs out the current user and clears the local cache.
  @override
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
  }

  /// Adds or removes an event ID from the user's registeredEventIds array.
  /// Uses Firestore arrayUnion/arrayRemove for atomic updates.
  @override
  Future<void> updateUserEvents(String eventId, {required bool add}) async {
    if (_currentUser == null) return;

    final docRef = _firestore.collection('users').doc(_currentUser!.uid);
    if (add) {
      await docRef.update({
        'registeredEventIds': FieldValue.arrayUnion([eventId]),
      });
    } else {
      await docRef.update({
        'registeredEventIds': FieldValue.arrayRemove([eventId]),
      });
    }

    // Refresh local cache after update
    _currentUser = await _fetchUserProfile(_currentUser!.uid);
  }

  /// Fetches user profile from Firestore by UID.
  /// Returns a default AppUser if the document does not exist.
  Future<AppUser> _fetchUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data()!, uid);
    }
    // Fallback: create profile from FirebaseAuth user info
    final firebaseUser = _auth.currentUser;
    return AppUser(
      uid: uid,
      email: firebaseUser?.email ?? '',
      name: firebaseUser?.displayName ?? '',
    );
  }

  /// Maps Firebase Auth error codes to user-friendly messages.
  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'user-not-found':
        return 'Invalid email or password';
      case 'wrong-password':
        return 'Invalid email or password';
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'email-already-in-use':
        return 'Email already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
