// week 3: every change to the database layout, one list of sql per version
// to change the tables later, add version 2 here and bump databaseVersion, old phones run just the new steps
const databaseVersion = 1;

const migrations = <int, List<String>>{
  1: [
    // accounts, sample crew have no email or password so they can't log in
    '''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT UNIQUE,
      password_hash TEXT,
      salt TEXT,
      bio TEXT NOT NULL DEFAULT '',
      created_at TEXT NOT NULL
    )
    ''',
    // one row per hike, the host points at the users table
    '''
    CREATE TABLE hikes (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      trail_name TEXT NOT NULL,
      location TEXT NOT NULL,
      meeting_spot TEXT NOT NULL,
      date_time TEXT NOT NULL,
      miles REAL NOT NULL,
      elevation_gain_feet INTEGER NOT NULL,
      cell_service TEXT NOT NULL,
      host_id INTEGER NOT NULL REFERENCES users(id),
      plan_text TEXT NOT NULL,
      photo_path TEXT NOT NULL,
      latitude REAL,
      longitude REAL
    )
    ''',
    // who's going on which hike, one row per person per hike
    '''
    CREATE TABLE hike_participants (
      hike_id TEXT NOT NULL REFERENCES hikes(id) ON DELETE CASCADE,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      PRIMARY KEY (hike_id, user_id)
    )
    ''',
    // the shared checklist, claimed_by is empty until someone claims it
    '''
    CREATE TABLE gear_items (
      id TEXT PRIMARY KEY,
      hike_id TEXT NOT NULL REFERENCES hikes(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      claimed_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
      packed INTEGER NOT NULL DEFAULT 0
    )
    ''',
    // each account's bookmarked hikes
    '''
    CREATE TABLE bookmarks (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      hike_id TEXT NOT NULL REFERENCES hikes(id) ON DELETE CASCADE,
      PRIMARY KEY (user_id, hike_id)
    )
    ''',
  ],
};
