import 'package:firebase_auth/firebase_auth.dart';

// week 4: talks to firebase auth, sign up, log in, log out and password reset
// firebase keeps you signed in between launches by itself, so the old saved session file is gone
class AuthService {
  final _auth = FirebaseAuth.instance;

  // sends the signed in uid whenever it changes, null when nobody is signed in
  Stream<String?> watchUserId() => _auth.authStateChanges().map((u) => u?.uid);

  // the email of whoever is signed in
  String get email => _auth.currentUser?.email ?? '';

  // makes a new account and hands back its uid
  Future<String> signUp(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user!.uid;
  }

  // logs into an existing account
  Future<void> logIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // signs out on this phone
  Future<void> logOut() => _auth.signOut();

  // emails a reset link
  Future<void> sendReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }
}
