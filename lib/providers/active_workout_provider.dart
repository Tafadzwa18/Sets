import 'package:flutter/foundation.dart';

import '../core/progression.dart';
import '../data/exercise_library.dart';
import '../data/programme.dart';
import '../data/training_repository.dart';
import '../models/workout_session.dart';
import '../models/workout_template.dart';
import 'progress_provider.dart';

/// The workout currently being performed. Every change is written straight
/// to SQLite, so an in-progress workout survives the app being closed.
class ActiveWorkoutProvider extends ChangeNotifier {
  ActiveWorkoutProvider(this._repo, this._progress);

  final TrainingRepository _repo;
  final ProgressProvider _progress;

  WorkoutSession? _session;

  /// The in-flight [start], so a double tap can't create two sessions.
  Future<void>? _starting;
  final Map<String, ProgressionHint> _hints = {};
  final Map<String, List<SetLog>> _previous = {};

  WorkoutSession? get session => _session;
  bool get hasActive => _session != null;

  WorkoutTemplate? get template =>
      _session == null ? null : Programme.byId(_session!.workoutId);

  ProgressionHint? hintFor(String exerciseId) => _hints[exerciseId];

  /// Sets logged for this exercise in the previous session (for "Previous").
  SetLog? previousSet(String exerciseId, int setIndex) {
    final prev = _previous[exerciseId];
    if (prev == null || setIndex >= prev.length) return null;
    return prev[setIndex];
  }

  List<SetLog> setsFor(String exerciseId) => (_session?.sets ?? [])
      .where((s) => s.exerciseId == exerciseId)
      .toList()
    ..sort((a, b) => a.setIndex.compareTo(b.setIndex));

  int get completedCount => _session?.completedSets.length ?? 0;
  int get totalCount => _session?.sets.length ?? 0;

  Future<void> loadActive() async {
    _session = await _repo.loadActiveSession();
    if (_session != null) _buildHints(template!);
    notifyListeners();
  }

  void _buildHints(WorkoutTemplate t) {
    _hints.clear();
    _previous.clear();
    for (final plan in t.exercises) {
      final last = _progress.lastSetsFor(plan.exerciseId);
      _previous[plan.exerciseId] = last;
      _hints[plan.exerciseId] =
          suggestNext(ExerciseLibrary.byId(plan.exerciseId), plan, last);
    }
  }

  /// Starts [t]. Concurrent calls share one start, and a call made while a
  /// workout is already active does nothing.
  Future<void> start(WorkoutTemplate t) {
    if (_session != null) return Future.value();
    return _starting ??= _start(t).whenComplete(() => _starting = null);
  }

  Future<void> _start(WorkoutTemplate t) async {
    _buildHints(t);
    final draft = WorkoutSession(workoutId: t.id, startedAt: DateTime.now());
    for (final plan in t.exercises) {
      final hint = _hints[plan.exerciseId];
      for (var i = 0; i < plan.sets; i++) {
        draft.sets.add(SetLog(
          sessionId: 0,
          exerciseId: plan.exerciseId,
          setIndex: i,
          weightKg: hint?.suggestedWeightKg,
        ));
      }
    }
    _session = await _repo.createSession(draft);
    notifyListeners();
  }

  Future<void> updateSet(SetLog set, {double? weightKg, int? reps}) async {
    set.weightKg = weightKg;
    set.reps = reps;
    await _repo.saveSet(set);
    notifyListeners();
  }

  /// Returns false when the set can't be completed yet (no reps entered).
  Future<bool> toggleComplete(SetLog set) async {
    if (!set.completed && (set.reps == null || set.reps! <= 0)) return false;
    set.completed = !set.completed;
    set.completedAt = set.completed ? DateTime.now() : null;
    await _repo.saveSet(set);
    notifyListeners();
    return true;
  }

  Future<void> addSet(String exerciseId) async {
    if (_session == null) return;
    final existing = setsFor(exerciseId);
    final last = existing.isEmpty ? null : existing.last;
    final set = SetLog(
      sessionId: _session!.id!,
      exerciseId: exerciseId,
      setIndex: existing.length,
      weightKg: last?.weightKg,
    );
    await _repo.saveSet(set);
    _session!.sets.add(set);
    notifyListeners();
  }

  Future<void> removeSet(SetLog set) async {
    if (_session == null || set.id == null) return;
    await _repo.deleteSet(set.id!);
    _session!.sets.remove(set);
    final remaining = setsFor(set.exerciseId);
    for (var i = 0; i < remaining.length; i++) {
      if (remaining[i].setIndex != i) {
        remaining[i].setIndex = i;
        await _repo.saveSet(remaining[i]);
      }
    }
    notifyListeners();
  }

  /// Name of the next exercise that still has open sets (for the timer).
  String? nextUpLabel() {
    final t = template;
    if (t == null) return null;
    for (final plan in t.exercises) {
      final open = setsFor(plan.exerciseId).where((s) => !s.completed);
      if (open.isNotEmpty) {
        final ex = ExerciseLibrary.byId(plan.exerciseId);
        return '${ex.name} · set ${open.first.setIndex + 1}';
      }
    }
    return null;
  }

  /// Completes the workout. Unfinished sets are dropped from the log.
  /// Saved in one transaction, so a crash can't leave it half-finished.
  Future<WorkoutSession?> finish({String? notes}) async {
    final s = _session;
    if (s == null) return null;
    final completedAt = DateTime.now();
    final finished = WorkoutSession(
      id: s.id,
      uuid: s.uuid,
      workoutId: s.workoutId,
      startedAt: s.startedAt,
      completedAt: completedAt,
      notes: notes,
      sets: s.sets.where((x) => x.completed).toList(),
    );
    await _repo.completeSession(finished);
    // Only touch in-memory state once the write has succeeded.
    s.sets.removeWhere((x) => !x.completed);
    s.completedAt = completedAt;
    s.notes = notes;
    _session = null;
    _hints.clear();
    _previous.clear();
    await _progress.load();
    notifyListeners();
    return s;
  }

  Future<void> discard() async {
    final s = _session;
    if (s?.id != null) await _repo.deleteSession(s!.id!);
    _session = null;
    notifyListeners();
  }

  void clear() {
    _session = null;
    _hints.clear();
    _previous.clear();
    notifyListeners();
  }
}
