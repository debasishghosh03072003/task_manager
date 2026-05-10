import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// Manages the authentication state and exposes auth operations to the UI.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider(this._authService);

  // ─── State ─────────────────────────────────────────────────────

  bool _isLoading = false;
  String? _errorMessage;
  User? _currentUser;

  // ─── Getters ───────────────────────────────────────────────────

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String? get userId => _currentUser?.uid;
  String get userDisplayName =>
      _currentUser?.displayName ?? _currentUser?.email?.split('@').first ?? 'User';
  String? get userEmail => _currentUser?.email;

  // ─── Auth State Stream ─────────────────────────────────────────

  /// Listens to the Firebase auth state stream and updates [_currentUser].
  void listenToAuthChanges() {
    _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  // ─── Sign Up ────────────────────────────────────────────────────

  /// Creates a new user account.
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Sign In ────────────────────────────────────────────────────

  /// Signs in with email and password.
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.signIn(email: email, password: password);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Sign Out ───────────────────────────────────────────────────

  /// Signs out the current user.
  Future<void> signOut() async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.signOut();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Clear Error ────────────────────────────────────────────────

  /// Manually clears the error message (e.g., when the form is resubmitted).
  void clearError() => _clearError();

  // ─── Private Helpers ────────────────────────────────────────────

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
}
