import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String adminEmail = 'admin@are.tn';

  bool get isAdmin {
    final user = _auth.currentUser;
    return user != null && user.email == adminEmail;
  }

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  // Returns User on success, null on any failure — never throws
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } catch (e) {
      return null;
    }
  }

  Future<User?> loginAsGuest() async {
    try {
      final credential = await _auth.signInAnonymously();
      return credential.user;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      // silently fail
    }
  }

  Future<void> createAdminAccount(String email, String password) async {
    try {
      try {
        await _auth.signInWithEmailAndPassword(email: email, password: password);
        await _auth.signOut();
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          await _auth.createUserWithEmailAndPassword(email: email, password: password);
          await _auth.signOut();
        } else if (e.code == 'wrong-password') {
          return;
        } else {
          rethrow;
        }
      }
    } catch (e) {
      //print('Warning: Could not create/verify admin account: $e');
    }
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
}
