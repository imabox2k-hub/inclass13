// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // _auth is the connection to Firebase Authentication
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── REGISTER ─────────────────────────────────────────────
  // Creates a brand new account with email + password
  Future<String?> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null; // null = no error = success!
    } on FirebaseAuthException catch (e) {
      // Return a human-friendly error message
      return _friendlyError(e.code);
    }
  }

  // ── SIGN IN ───────────────────────────────────────────────
  // Logs in an existing user
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _friendlyError(e.code);
    }
  }

  // ── SIGN OUT ──────────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ── CHANGE PASSWORD ───────────────────────────────────────
  Future<String?> changePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'No user is logged in.';
      await user.updatePassword(newPassword);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _friendlyError(e.code);
    }
  }

  // ── GET CURRENT USER ──────────────────────────────────────
  // Returns the currently logged-in user (or null if logged out)
  User? get currentUser => _auth.currentUser;

  // ── HELPER: turn Firebase error codes into plain English ──
  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'That email is already registered. Try logging in.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'requires-recent-login':
        return 'Please sign out and sign in again before changing your password.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
