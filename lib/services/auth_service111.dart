import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Admin email constant
  static const String adminEmail = 'admin@are.tn';
  
  // ─── AUTHENTICATION STATE ────────────────────────────────

  /// Check if current user is admin
  bool get isAdmin {
    final user = _auth.currentUser;
    return user != null && user.email == adminEmail;
  }

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // ─── LOGIN ───────────────────────────────────────────────

  /// Login with email and password
  /// Returns User if successful, null if failed
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found with this email.');
        case 'wrong-password':
          throw Exception('Incorrect password.');
        case 'invalid-email':
          throw Exception('Invalid email address.');
        case 'user-disabled':
          throw Exception('This account has been disabled.');
        case 'too-many-requests':
          throw Exception('Too many failed attempts. Please try again later.');
        default:
          throw Exception('Login failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Login as guest (anonymous user)
  Future<User?> loginAsGuest() async {
    try {
      final credential = await _auth.signInAnonymously();
      return credential.user;
    } catch (e) {
      throw Exception('Failed to login as guest: $e');
    }
  }

  // ─── LOGOUT ──────────────────────────────────────────────

  /// Sign out current user
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to logout: $e');
    }
  }

  // ─── ADMIN ACCOUNT CREATION ──────────────────────────────

  /// Create admin account if it doesn't exist
  /// This is called once when the app starts
  Future<void> createAdminAccount(String email, String password) async {
    try {
      // Check if admin account already exists by trying to sign in
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        // If sign in succeeds, account exists - sign out
        await _auth.signOut();
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          // Account doesn't exist, create it
          await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          // Sign out after creating
          await _auth.signOut();
        } else if (e.code == 'wrong-password') {
          // Account exists but password is wrong - this is fine
          // Just means the account was created with a different password
          return;
        } else {
          // Some other error
          throw e;
        }
      }
    } catch (e) {
      // Silently fail - admin account creation is not critical
      // The admin can still login if the account exists
      //print('Warning: Could not create/verify admin account: $e');
    }
  }

  // ─── PASSWORD RESET ──────────────────────────────────────

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found with this email.');
        case 'invalid-email':
          throw Exception('Invalid email address.');
        default:
          throw Exception('Failed to send reset email: ${e.message}');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // ─── USER MANAGEMENT ─────────────────────────────────────

  /// Update user email
  Future<void> updateEmail(String newEmail) async {
    try {
      await _auth.currentUser?.verifyBeforeUpdateEmail(newEmail.trim());
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  /// Delete current user account
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  // ─── AUTH STATE STREAM ───────────────────────────────────

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Stream of user changes (includes email verification, etc.)
  Stream<User?> get userChanges => _auth.userChanges();
}
