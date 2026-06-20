import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// ViewModel for authentication state and operations.
/// Manages login, registration, Google sign-in, and session persistence.
class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Whether Google sign-in returned a new user who needs role selection
  bool _needsRoleSelection = false;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get needsRoleSelection => _needsRoleSelection;
  String get userRole => _currentUser?.role ?? '';

  /// Stream of Firebase Auth state changes
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  /// Initialize — check if user is already signed in
  Future<void> initialize() async {
    final firebaseUser = _authService.currentUser;
    if (firebaseUser != null) {
      try {
        _currentUser = await _authService.getUserProfile(firebaseUser.uid);
        notifyListeners();
      } catch (e) {
        // Profile doesn't exist yet (e.g., Google sign-in without role selection)
        _needsRoleSelection = true;
        notifyListeners();
      }
    }
  }

  /// Register with email and password
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.registerWithEmail(
        email: email,
        password: password,
        name: name,
        role: role,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Registration failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  /// Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Sign in failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        // New Google user — needs role selection
        _needsRoleSelection = true;
        _setLoading(false);
        return false;
      }
      _currentUser = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Google sign-in failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  /// Complete Google sign-in after role selection
  Future<bool> completeGoogleSignIn(String role) async {
    _setLoading(true);
    _clearError();

    try {
      final firebaseUser = _authService.currentUser;
      if (firebaseUser == null) {
        _setError('No signed-in user found.');
        _setLoading(false);
        return false;
      }

      _currentUser = await _authService.createGoogleUserProfile(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        role: role,
      );
      _needsRoleSelection = false;
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to complete profile setup.');
      _setLoading(false);
      return false;
    }
  }

  /// Update user profile
  Future<void> updateProfile(UserModel updatedUser) async {
    _setLoading(true);
    try {
      await _authService.updateUserProfile(updatedUser);
      _currentUser = updatedUser;
      _setLoading(false);
    } catch (e) {
      _setError('Failed to update profile.');
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _needsRoleSelection = false;
    notifyListeners();
  }

  /// Send password reset email
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.sendPasswordReset(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to send reset email.');
      _setLoading(false);
      return false;
    }
  }

  // ─── PRIVATE HELPERS ──────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Map Firebase Auth error codes to user-friendly messages
  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
