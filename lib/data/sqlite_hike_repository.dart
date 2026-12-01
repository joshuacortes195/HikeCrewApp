import 'package:sqflite/sqflite.dart';

import '../models/gear_item.dart';
import '../models/hike.dart';
import 'app_database.dart';
import 'hike_repository.dart';
import 'hike_rows.dart';

// week 3: the real repository, reads and writes hikes in the sqlite database on the phone
class SqliteHikeRepository implements HikeRepository {
  // loads every hike, then the crews and gear, and puts them together
  @override
  Future<List<Hike>> fetchHikes() async {
    final db = await appDatabase();
    // each hike with the host's name pulled from the users table
    final hikeRows = await db.rawQuery('''
      SELECT hikes.*, users.name AS host_name
      FROM hikes JOIN users ON users.id = hikes.host_id
      ORDER BY hikes.date_time
    ''');
    // everyone going on every hike
    final crewRows = await db.query('hike_participants', orderBy: 'rowid');
    // every gear item with the name of whoever claimed it
    final gearRows = await db.rawQuery('''
      SELECT gear_items.*, users.name AS claimer_name
      FROM gear_items LEFT JOIN users ON users.id = gear_items.claimed_by
      ORDER BY gear_items.rowid
    ''');

    // sorts the crew and gear rows into lists for each hike
    final crews = <String, List<int>>{};
    for (final row in crewRows) {
      crews
          .putIfAbsent(row['hike_id'] as String, () => [])
          .add(row['user_id'] as int);
    }
    final gear = <String, List<GearItem>>{};
    for (final row in gearRows) {
      gear
          .putIfAbsent(row['hike_id'] as String, () => [])
          .add(gearFromRow(row));
    }

    return [
      for (final row in hikeRows)
        hikeFromRow(row, crews[row['id']] ?? [], gear[row['id']] ?? []),
    ];
  }

  // saves the hike and its host as the first one going, all or nothing
  @override
  Future<void> addHike(Hike hike) async {
    final db = await appDatabase();
    await db.transaction((txn) async {
      await txn.insert('hikes', hikeToRow(hike));
      for (final userId in hike.crewIds) {
        await txn.insert('hike_participants', {
          'hike_id': hike.id,
          'user_id': userId,
        });
      }
    });
  }

  // adds you to the crew, ignore means tapping twice won't break anything
  @override
  Future<void> joinHike(String hikeId, int userId) async {
    final db = await appDatabase();
    await db.insert('hike_participants', {
      'hike_id': hikeId,
      'user_id': userId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // takes you off the crew
  @override
  Future<void> leaveHike(String hikeId, int userId) async {
    final db = await appDatabase();
    await db.delete(
      'hike_participants',
      where: 'hike_id = ? AND user_id = ?',
      whereArgs: [hikeId, userId],
    );
  }

  // updates a gear item after a claim or pack, or adds it if it's new
  // updating in place keeps the checklist in the same order
  @override
  Future<void> saveGear(String hikeId, GearItem item) async {
    final db = await appDatabase();
    final changed = await db.update(
      'gear_items',
      gearToRow(hikeId, item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    if (changed == 0) await db.insert('gear_items', gearToRow(hikeId, item));
  }

  // the hike ids this account bookmarked
  @override
  Future<Set<String>> savedHikeIds(int userId) async {
    final db = await appDatabase();
    final rows = await db.query(
      'bookmarks',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return {for (final row in rows) row['hike_id'] as String};
  }

  // saves or removes one bookmark
  @override
  Future<void> setSaved(int userId, String hikeId, bool saved) async {
    final db = await appDatabase();
    if (saved) {
      await db.insert('bookmarks', {
        'user_id': userId,
        'hike_id': hikeId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete(
        'bookmarks',
        where: 'user_id = ? AND hike_id = ?',
        whereArgs: [userId, hikeId],
      );
    }
  }
}
