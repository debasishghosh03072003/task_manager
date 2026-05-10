import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_utils.dart';

/// Service layer for Firebase Authentication operations.
///
/// Handles sign-up, sign-in, sign-out, and exposes the auth state stream.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── Auth State ────────────────────────────────────────────────

  /// Stream of [User?] that reflects the current authentication state.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently signed-in [User], or null if not authenticated.
  User? get currentUser => _auth.currentUser;

  /// Returns the UID of the currently signed-in user.
  String? get currentUserId => _auth.currentUser?.uid;

  // ─── Sign Up ────────────────────────────────────────────────────

  /// Creates a new account with [email] and [password].
  ///
  /// Returns the [UserCredential] on success.
  /// Throws a human-readable [String] message on failure.
  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Optionally update the display name.
      if (displayName != null && displayName.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(displayName.trim());
        await credential.user?.reload();
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AppUtils.parseFirebaseError(e.code);
    } catch (_) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // ─── Sign In ────────────────────────────────────────────────────

  /// Signs in with [email] and [password].
  ///
  /// Returns the [UserCredential] on success.
  /// Throws a human-readable [String] message on failure.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppUtils.parseFirebaseError(e.code);
    } catch (_) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // ─── Sign Out ───────────────────────────────────────────────────

  /// Signs out the currently authenticated user.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AppUtils.parseFirebaseError(e.code);
    } catch (_) {
      throw 'Failed to sign out. Please try again.';
    }
  }

  // ─── Password Reset ─────────────────────────────────────────────

  /// Sends a password reset email to [email].
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppUtils.parseFirebaseError(e.code);
    } catch (_) {
      throw 'Failed to send reset email. Please try again.';
    }
  }
}
