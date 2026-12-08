import 'package:cloud_firestore/cloud_firestore.dart';

// week 3: the signed in person
// week 4: their firebase uid plus the users/{uid} document with their name and bio
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.createdAt,
  });

  final String id; // week 4: the firebase uid
  final String name;
  final String email;
  final String bio;
  final DateTime createdAt; // shows as "Since '26" on the profile

  // week 4: builds a user from their users document, the email comes from firebase auth
  factory AppUser.fromMap(String id, String email, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['displayName'] as String? ?? '',
      email: email,
      bio: data['bio'] as String? ?? '',
      // null for a moment after sign up, until the server stamps the time
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // makes a copy with a new name and bio, used by edit profile
  AppUser copyWith({String? name, String? bio}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      bio: bio ?? this.bio,
      createdAt: createdAt,
    );
  }
}
