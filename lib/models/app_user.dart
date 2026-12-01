// week 3: one account saved on this phone, the signed in person or a sample crew member
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.createdAt,
    this.password = '',
  });

  final int id;
  final String name;
  final String email;
  final String bio;
  final DateTime createdAt; // shows as "Since '26" on the profile
  // empty for the sample crew, so nobody can log in as them
  final String password;

  // builds a user from a row in the users table
  factory AppUser.fromRow(Map<String, Object?> row) {
    return AppUser(
      id: row['id'] as int,
      name: row['name'] as String,
      email: (row['email'] as String?) ?? '',
      bio: row['bio'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      password: (row['password'] as String?) ?? '',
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
      password: password,
    );
  }
}
