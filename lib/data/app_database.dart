import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'hike_rows.dart';
import 'migrations.dart';
import 'sample_data.dart';

// week 3: the open database, shared by every repository
Database? _db;

// hands back the database, opening it the first time, if opening fails the next call tries again
Future<Database> appDatabase() async {
  return _db ??= await _open();
}

// opens the hikecrew database file on the phone, making it and adding the sample hikes the first time
Future<Database> _open() async {
  final folder = await getDatabasesPath();
  return openDatabase(
    join(folder, 'hikecrew.db'),
    version: databaseVersion,
    // sqlite ignores foreign keys unless we switch them on every time
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    // brand new install, build every table then add the sample hikes
    onCreate: (db, version) async {
      await _migrate(db, 0, version);
      await _seed(db);
    },
    // app update with a newer layout, only runs the steps this phone is missing
    onUpgrade: _migrate,
  );
}

// runs the sql for each version between the old one and the new one
Future<void> _migrate(Database db, int from, int to) async {
  for (var version = from + 1; version <= to; version++) {
    for (final sql in migrations[version]!) {
      await db.execute(sql);
    }
  }
}

// saves the sample crew and hikes, only runs once when the database is first made
Future<void> _seed(Database db) async {
  final batch = db.batch();
  for (final user in sampleUsers) {
    batch.insert('users', {
      'id': user.id,
      'name': user.name,
      'created_at': user.createdAt.toIso8601String(),
    });
  }
  for (final hike in sampleHikes()) {
    batch.insert('hikes', hikeToRow(hike));
    for (final userId in hike.crewIds) {
      batch.insert('hike_participants', {
        'hike_id': hike.id,
        'user_id': userId,
      });
    }
    for (final item in hike.gear) {
      batch.insert('gear_items', gearToRow(hike.id, item));
    }
  }
  await batch.commit(noResult: true);
}
