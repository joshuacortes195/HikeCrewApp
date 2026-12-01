import 'package:flutter/foundation.dart';

import '../data/password_hasher.dart';
import '../data/session_store.dart';
import '../data/user_repository.dart';
import '../models/account_rules.dart';
import '../models/app_user.dart';

// week 3: who's signed in, handles sign up, log in, log out and edit profile
// accounts are only saved on this phone, there's no server yet
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._users, this._session);

  final UserRepository _users;
  final SessionStore _session;

  AppUser? _user;
  bool _isReady = false; // false until we've checked for a saved session
  bool _failed = false; // true if the database wouldn't open

  AppUser? get user => _user;
  bool get isReady => _isReady;
  bool get failed => _failed;

  // runs when the app opens, signs you back in if you never logged out
  Future<void> restoreSession() async {
    _failed = false;
    _isReady = false;
    notifyListeners();
    try {
      final id = await _session.savedUserId();
      if (id != null) _user = await _users.findById(id);
    } catch (_) {
      _failed = true;
    }
    _isReady = true;
    notifyListeners();
  }

  // makes a new account, hands back an error message or null if it worked
  Future<String?> signUp(String name, String email, String password) async {
    final cleaned = cleanEmail(email);
    if (await _users.findByEmail(cleaned) != null) {
      return 'An account with that email already exists. Try logging in.';
    }
    final salt = newSalt();
    final user = await _users.create(
      name: name.trim(),
      email: cleaned,
      passwordHash: hashPassword(password, salt),
      salt: salt,
    );
    await _signIn(user);
    return null;
  }

  // checks the email and password, hands back an error message or null if it worked
  Future<String?> logIn(String email, String password) async {
    final user = await _users.findByEmail(cleanEmail(email));
    if (user == null ||
        !passwordMatches(password, user.salt, user.passwordHash)) {
      return 'Wrong email or password';
    }
    await _signIn(user);
    return null;
  }

  // saves the session and tells the app to switch to the home screen
  Future<void> _signIn(AppUser user) async {
    await _session.save(user.id);
    _user = user;
    notifyListeners();
  }

  // forgets the session and sends you back to login
  Future<void> logOut() async {
    await _session.clear();
    _user = null;
    notifyListeners();
  }

  // saves a new name and bio to the database from edit profile
  Future<void> updateProfile(String name, String bio) async {
    final user = _user;
    if (user == null) return;
    await _users.updateProfile(user.id, name.trim(), bio.trim());
    _user = user.copyWith(name: name.trim(), bio: bio.trim());
    notifyListeners();
  }
}
