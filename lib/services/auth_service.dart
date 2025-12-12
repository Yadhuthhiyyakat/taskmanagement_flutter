import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to listen to authentication state changes (Logged in/out)
  Stream<User?> get user => _auth.authStateChanges();

  // 1. SIGN IN with Email and Password
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Sign in failed';
    } catch (e) {
      throw e.toString();
    }
  }

  // 2. SIGN UP with Email and Password
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Sign up failed';
    } catch (e) {
      throw e.toString();
    }
  }

  // 3. SIGN OUT
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
