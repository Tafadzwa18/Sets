import 'package:sqflite/sqflite.dart';

import '../models/user_profile.dart';
import '../models/workout_session.dart';
import 'db/app_database.dart';

/// Storage contract used by the providers. V1 ships the SQLite
/// implementation; a future `SyncingTrainingRepository` can wrap it and push
/// changes (by `uuid` / `updated_at`) to an API in front of Neon.
abstract class TrainingRepository {
  Future<UserProfile?> loadProfile();
  Future<void> saveProfile(UserProfile profile);

  Future<WorkoutSession?> loadActiveSession();
  Future<WorkoutSession> createSession(WorkoutSession session);
  Future<void> updateSession(WorkoutSession session);
  Future<void> deleteSession(int sessionId);

  /// Marks [session] complete and deletes any of its stored sets that are
  /// not in `session.sets`, atomically.
  Future<void> completeSession(WorkoutSession session);

  Future<SetLog> saveSet(SetLog set);
  Future<void> deleteSet(int setId);

  Future<List<WorkoutSession>> loadCompletedSessions();

  Future<String?> loadWeeklyNotes(DateTime weekStart);
  Future<void> saveWeeklyNotes(DateTime weekStart, String notes);

  Future<void> resetAll();
}

class SqliteTrainingRepository implements TrainingRepository {
  SqliteTrainingRepository(this._appDb);

  final AppDatabase _appDb;
  Database get _db => _appDb.db;

  static String _now() => DateTime.now().toUtc().toIso8601String();
  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<UserProfile?> loadProfile() async {
    final rows = await _db.query('profile', where: 'id = 1');
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _db.insert('profile', profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SetLog>> _setsFor(DatabaseExecutor ex, int sessionId) async {
    final rows = await ex.query('set_logs',
        where: 'session_id = ?',
        whereArgs: [sessionId],
        orderBy: 'id ASC');
    return rows.map(SetLog.fromMap).toList();
  }

  @override
  Future<WorkoutSession?> loadActiveSession() async {
    final rows = await _db.query('sessions',
        where: 'completed_at IS NULL', orderBy: 'started_at DESC', limit: 1);
    if (rows.isEmpty) return null;
    final id = rows.first['id'] as int;
    return WorkoutSession.fromMap(rows.first, sets: await _setsFor(_db, id));
  }

  @override
  Future<WorkoutSession> createSession(WorkoutSession session) async {
    return _db.transaction((txn) async {
      final id = await txn.insert('sessions', session.toMap());
      session.id = id;
      for (final s in session.sets) {
        final row = s.toMap()..['session_id'] = id;
        s.id = await txn.insert('set_logs', row);
      }
      return WorkoutSession.fromMap(
        (await txn.query('sessions', where: 'id = ?', whereArgs: [id])).first,
        sets: await _setsFor(txn, id),
      );
    });
  }

  @override
  Future<void> updateSession(WorkoutSession session) async {
    await _db.update('sessions', session.toMap(),
        where: 'id = ?', whereArgs: [session.id]);
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    await _db.delete('sessions', where: 'id = ?', whereArgs: [sessionId]);
  }

  @override
  Future<void> completeSession(WorkoutSession session) async {
    await _db.transaction((txn) async {
      final keep = [for (final s in session.sets) s.id].whereType<int>().toList();
      await txn.delete(
        'set_logs',
        where: keep.isEmpty
            ? 'session_id = ?'
            : 'session_id = ? AND id NOT IN (${List.filled(keep.length, '?').join(',')})',
        whereArgs: [session.id, ...keep],
      );
      await txn.update('sessions', session.toMap(),
          where: 'id = ?', whereArgs: [session.id]);
    });
  }

  @override
  Future<SetLog> saveSet(SetLog set) async {
    if (set.id == null) {
      set.id = await _db.insert('set_logs', set.toMap());
    } else {
      await _db.update('set_logs', set.toMap(),
          where: 'id = ?', whereArgs: [set.id]);
    }
    return set;
  }

  @override
  Future<void> deleteSet(int setId) async {
    await _db.delete('set_logs', where: 'id = ?', whereArgs: [setId]);
  }

  @override
  Future<List<WorkoutSession>> loadCompletedSessions() async {
    final sessions = await _db.query('sessions',
        where: 'completed_at IS NOT NULL', orderBy: 'started_at DESC');
    final sets = await _db.rawQuery('''
      SELECT s.* FROM set_logs s
      JOIN sessions x ON x.id = s.session_id
      WHERE x.completed_at IS NOT NULL
      ORDER BY s.id ASC''');
    final bySession = <int, List<SetLog>>{};
    for (final row in sets) {
      final log = SetLog.fromMap(row);
      bySession.putIfAbsent(log.sessionId, () => []).add(log);
    }
    return sessions
        .map((m) => WorkoutSession.fromMap(m,
            sets: bySession[m['id'] as int] ?? []))
        .toList();
  }

  @override
  Future<String?> loadWeeklyNotes(DateTime weekStart) async {
    final rows = await _db.query('weekly_notes',
        where: 'week_start = ?', whereArgs: [_day(weekStart)]);
    return rows.isEmpty ? null : rows.first['notes'] as String;
  }

  @override
  Future<void> saveWeeklyNotes(DateTime weekStart, String notes) async {
    await _db.insert(
      'weekly_notes',
      {'week_start': _day(weekStart), 'notes': notes, 'updated_at': _now()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> resetAll() async {
    await _db.transaction((txn) async {
      await txn.delete('set_logs');
      await txn.delete('sessions');
      await txn.delete('weekly_notes');
      await txn.delete('profile');
    });
  }
}
