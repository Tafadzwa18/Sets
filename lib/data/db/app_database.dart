import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite store — the single source of truth on the device.
///
/// Every user-data table carries a `uuid` and `updated_at` column so rows can
/// later be pushed to / pulled from the Neon (PostgreSQL) backend with
/// last-write-wins reconciliation, without changing the local schema.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const _name = 'sets.db';
  static const _version = 1;

  static Future<AppDatabase> open() async {
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, _name),
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
    );
    return AppDatabase._(db);
  }

  static Future<void> _create(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        height_cm REAL,
        weight_kg REAL,
        age INTEGER,
        sex TEXT NOT NULL,
        goal TEXT NOT NULL,
        experience TEXT NOT NULL,
        programme_start TEXT NOT NULL,
        default_rest_seconds INTEGER NOT NULL DEFAULT 90,
        notifications_enabled INTEGER NOT NULL DEFAULT 1,
        updated_at TEXT NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,
        workout_id TEXT NOT NULL,
        started_at TEXT NOT NULL,
        completed_at TEXT,
        notes TEXT,
        updated_at TEXT NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE set_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL UNIQUE,
        session_id INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
        exercise_id TEXT NOT NULL,
        set_index INTEGER NOT NULL,
        weight_kg REAL,
        reps INTEGER,
        completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        updated_at TEXT NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE weekly_notes (
        week_start TEXT PRIMARY KEY,
        notes TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )''');
    batch.execute(
        'CREATE INDEX idx_sessions_started ON sessions(started_at)');
    batch.execute(
        'CREATE INDEX idx_sets_session ON set_logs(session_id)');
    batch.execute(
        'CREATE INDEX idx_sets_exercise ON set_logs(exercise_id)');
    await batch.commit(noResult: true);
  }
}
