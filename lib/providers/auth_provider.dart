import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/auth_service.dart';
import '../data/user_repository.dart';
import '../models/account_rules.dart';
import '../models/app_user.dart';
import '../models/auth_errors.dart';

// week 3: who's signed in, handles sign up, log in, log out and edit profile
// week 4: real accounts with firebase auth, and the profile comes live from the users document
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth, this._users) {
    // firebase tells us right away if someone is still signed in from last time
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

  // week 4: runs every time someone signs in or out, then listens to their profile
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
            // no profile yet, like right after sign up, so make one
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

  // week 4: makes the profile with the sign up name, or the start of the email if there isn't one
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

  // week 4: the try again button when the profile wouldn't load
  void retry() => _onUserId(_userId);

  // makes a new account, hands back an error message or null if it worked
  // week 4: firebase auth makes the account, then we save the users document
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

  // logs into an account, hands back an error message or null if it worked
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

  // week 4: emails a reset link, hands back an error message or null if it went out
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

  // signs out and tells the app to switch back to login
  // week 4: clears the user first so the hike listeners stop before firebase signs out
  Future<void> logOut() async {
    _profileSub?.cancel();
    _user = null;
    notifyListeners();
    await _auth.logOut();
  }

  // saves a new name and bio from edit profile, the live profile picks up the change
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
