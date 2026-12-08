import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

// week 3: saves and finds accounts
// week 4: now the users/{uid} documents in firestore, with the name, bio and when they joined
class UserRepository {
  final _users = FirebaseFirestore.instance.collection('users');

  // listens to one person's profile, null if the document isn't there yet
  // skips "not there" answers from the offline cache so we only make a profile when the server says it's missing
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

  // makes the profile document right after sign up
  Future<void> create(String id, String name) {
    return _users.doc(id).set({
      'displayName': name,
      'bio': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // saves a new name and bio from edit profile
  Future<void> updateProfile(String id, String name, String bio) {
    return _users.doc(id).update({'displayName': name, 'bio': bio});
  }
}
