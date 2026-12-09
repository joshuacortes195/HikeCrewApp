import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/auth_service.dart';
import '../data/user_repository.dart';
import '../models/account_rules.dart';
import '../models/app_user.dart';
import '../models/auth_errors.dart';

// week 3: sign up, log in, log out and edit profile
// week 4: firebase auth plus the live users doc
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth, this._users) {
    // firebase knows right away if you're still signed in
    _authSub = _auth.watchUserId().listen(_onUserId);
  }

  final AuthService _auth;
  final UserRepository _users;
  StreamSubscription<String?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  AppUser? _user;
  String? _userId; // week 4: the signed in uid, even before the profile loads
  String? _signUpName; // week 4: the name typed on sign up, used if the profile is missing
  bool _isReady = false; // false until we know if someone is signed in
  bool _failed = false; // week 4: true if the profile couldn't load

  AppUser? get user => _user;
  bool get isReady => _isReady;
  bool get failed => _failed;

  // week 4: runs on sign in or out, then follows the profile
  void _onUserId(String? id) {
    _userId = id;
    _profileSub?.cancel();
    _failed = false;
    if (id == null) {
      _user = null;
      _isReady = true;
      notifyListeners();
      return;
    }
    _isReady = false;
    notifyListeners();
    _profileSub = _users
        .watchUser(id, _auth.email)
        .listen(
          (user) {
            // no profile yet, so make one
            if (user == null) {
              _makeMissingProfile(id);
              return;
            }
            _user = user;
            _isReady = true;
            notifyListeners();
          },
          onError: (_) {
            _failed = true;
            _isReady = true;
            notifyListeners();
          },
        );
  }

  // week 4: makes the profile, sign up name or start of the email
  Future<void> _makeMissingProfile(String id) async {
    final name = _signUpName ?? _auth.email.split('@').first;
    try {
      await _users.create(id, name);
    } catch (_) {
      _failed = true;
      _isReady = true;
      notifyListeners();
    }
  }

  // week 4: try again when the profile didn't load
  void retry() => _onUserId(_userId);

  // makes an account, returns an error or null
  // week 4: firebase account first, then the users doc
  Future<String?> signUp(String name, String email, String password) async {
    _signUpName = name.trim();
    try {
      final id = await _auth.signUp(cleanEmail(email), password);
      await _users.create(id, name.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return authMessage(e.code);
    } catch (_) {
      return authMessage('');
    }
  }

  // logs in, returns an error or null
  Future<String?> logIn(String email, String password) async {
    _signUpName = null;
    try {
      await _auth.logIn(cleanEmail(email), password);
      return null;
    } on FirebaseAuthException catch (e) {
      return authMessage(e.code);
    } catch (_) {
      return authMessage('');
    }
  }

  // week 4: sends a reset email, error or null
  Future<String?> sendReset(String email) async {
    try {
      await _auth.sendReset(cleanEmail(email));
      return null;
    } on FirebaseAuthException catch (e) {
      return authMessage(e.code);
    } catch (_) {
      return authMessage('');
    }
  }

  // signs out, the app goes back to login
  // week 4: clears the user first so listeners stop
  Future<void> logOut() async {
    _profileSub?.cancel();
    _user = null;
    notifyListeners();
    await _auth.logOut();
  }

  // saves name and bio, the live profile updates
  Future<void> updateProfile(String name, String bio) async {
    final user = _user;
    if (user == null) return;
    await _users.updateProfile(user.id, name.trim(), bio.trim());
  }

  // week 4: stops listening when the app closes
  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
