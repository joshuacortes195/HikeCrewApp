import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

// week 3: saves and finds accounts
// week 4: users/{uid} docs in firestore
class UserRepository {
  final _users = FirebaseFirestore.instance.collection('users');

  // one profile, live, null if it's missing
  // skips offline cache misses, only the server can say it's missing
  Stream<AppUser?> watchUser(String id, String email) {
    return _users
        .doc(id)
        .snapshots()
        .where((snap) => snap.exists || !snap.metadata.isFromCache)
        .map((snap) {
          final data = snap.data();
          return data == null ? null : AppUser.fromMap(id, email, data);
        });
  }

  // makes the profile doc right after sign up
  Future<void> create(String id, String name) {
    return _users.doc(id).set({
      'displayName': name,
      'bio': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // saves a new name and bio
  Future<void> updateProfile(String id, String name, String bio) {
    return _users.doc(id).update({'displayName': name, 'bio': bio});
  }
}
