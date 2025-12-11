import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // REGISTER
  Future<User?> register(String email, String password) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return cred.user;
    } catch (e) {
      print("REGISTER ERROR: $e");
      rethrow; // lempar error supaya bisa ditangkap UI
    }
  }

  // LOGIN
  Future<User?> login(String email, String password) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return cred.user;
    } catch (e) {
      print("LOGIN ERROR: $e");
      rethrow;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  // CHECK CURRENT USER
  User? get currentUser {
    return _auth.currentUser;
  }

  // STREAM UNTUK CEK LOGIN/LOGOUT REALTIME
  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }
}
