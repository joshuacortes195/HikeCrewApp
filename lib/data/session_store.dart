import 'package:shared_preferences/shared_preferences.dart';

// week 3: remembers who's signed in, so closing and reopening the app skips the login screen
class SessionStore {
  static const _key = 'signed_in_user_id';

  // the saved user id, or null if nobody is signed in
  Future<int?> savedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key);
  }

  // saves the user id after log in or sign up
  Future<void> save(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, userId);
  }

  // forgets it on log out
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
