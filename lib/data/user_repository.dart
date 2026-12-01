import '../models/app_user.dart';
import 'app_database.dart';

// week 3: saves and finds accounts in the users table
class UserRepository {
  // finds the account for an email at log in and sign up, null if there isn't one
  Future<AppUser?> findByEmail(String email) async {
    final db = await appDatabase();
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return rows.isEmpty ? null : AppUser.fromRow(rows.first);
  }

  // finds the account for the saved session when the app opens
  Future<AppUser?> findById(int id) async {
    final db = await appDatabase();
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromRow(rows.first);
  }

  // saves a new account with the hash and salt, never the plain password
  Future<AppUser> create({
    required String name,
    required String email,
    required String passwordHash,
    required String salt,
  }) async {
    final db = await appDatabase();
    final id = await db.insert('users', {
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'salt': salt,
      'created_at': DateTime.now().toIso8601String(),
    });
    return (await findById(id))!;
  }

  // saves a new name and bio from edit profile
  Future<void> updateProfile(int id, String name, String bio) async {
    final db = await appDatabase();
    await db.update(
      'users',
      {'name': name, 'bio': bio},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
