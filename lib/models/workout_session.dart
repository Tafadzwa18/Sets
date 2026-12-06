import '../core/ids.dart';

/// A single logged set. For timed exercises `reps` holds seconds.
class SetLog {
  SetLog({
    this.id,
    String? uuid,
    required this.sessionId,
    required this.exerciseId,
    required this.setIndex,
    this.weightKg,
    this.reps,
    this.completed = false,
    this.completedAt,
  }) : uuid = uuid ?? newId();

  int? id;
  final String uuid;
  final int sessionId;
  final String exerciseId;
  int setIndex;
  double? weightKg;
  int? reps;
  bool completed;
  DateTime? completedAt;

  double get volume => (weightKg ?? 0) * (reps ?? 0);

  /// Epley estimated one-rep max.
  double get estimatedOneRepMax {
    final w = weightKg ?? 0;
    final r = reps ?? 0;
    if (w <= 0 || r <= 0) return 0;
    if (r == 1) return w;
    return w * (1 + r / 30);
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'session_id': sessionId,
        'exercise_id': exerciseId,
        'set_index': setIndex,
        'weight_kg': weightKg,
        'reps': reps,
        'completed': completed ? 1 : 0,
        'completed_at': completedAt?.toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  factory SetLog.fromMap(Map<String, Object?> m) => SetLog(
        id: m['id'] as int,
        uuid: m['uuid'] as String,
        sessionId: m['session_id'] as int,
        exerciseId: m['exercise_id'] as String,
        setIndex: m['set_index'] as int,
        weightKg: (m['weight_kg'] as num?)?.toDouble(),
        reps: m['reps'] as int?,
        completed: (m['completed'] as int) == 1,
        completedAt: m['completed_at'] == null
            ? null
            : DateTime.parse(m['completed_at'] as String).toLocal(),
      );
}

class WorkoutSession {
  WorkoutSession({
    this.id,
    String? uuid,
    required this.workoutId,
    required this.startedAt,
    this.completedAt,
    this.notes,
    List<SetLog>? sets,
  })  : uuid = uuid ?? newId(),
        sets = sets ?? [];

  int? id;
  final String uuid;

  /// 'A', 'B' or 'C'.
  final String workoutId;
  final DateTime startedAt;
  DateTime? completedAt;
  String? notes;
  final List<SetLog> sets;

  bool get isCompleted => completedAt != null;

  Duration get duration =>
      (completedAt ?? DateTime.now()).difference(startedAt);

  Iterable<SetLog> get completedSets => sets.where((s) => s.completed);

  double get totalVolume =>
      completedSets.fold(0.0, (sum, s) => sum + s.volume);

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'uuid': uuid,
        'workout_id': workoutId,
        'started_at': startedAt.toUtc().toIso8601String(),
        'completed_at': completedAt?.toUtc().toIso8601String(),
        'notes': notes,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  factory WorkoutSession.fromMap(Map<String, Object?> m,
          {List<SetLog>? sets}) =>
      WorkoutSession(
        id: m['id'] as int,
        uuid: m['uuid'] as String,
        workoutId: m['workout_id'] as String,
        startedAt: DateTime.parse(m['started_at'] as String).toLocal(),
        completedAt: m['completed_at'] == null
            ? null
            : DateTime.parse(m['completed_at'] as String).toLocal(),
        notes: m['notes'] as String?,
        sets: sets,
      );
}
