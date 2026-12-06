import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/dates.dart';
import '../data/exercise_library.dart';
import '../data/training_repository.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';

class ExercisePoint {
  const ExercisePoint({
    required this.date,
    required this.topWeight,
    required this.bestReps,
    required this.estimatedOneRepMax,
  });

  final DateTime date;
  final double topWeight;
  final int bestReps;
  final double estimatedOneRepMax;
}

class StrengthImprovement {
  const StrengthImprovement({
    required this.exercise,
    required this.first,
    required this.best,
    required this.sessions,
  });

  final Exercise exercise;
  final ExercisePoint first;
  final ExercisePoint best;
  final int sessions;

  /// Uses load for weighted moves, reps/seconds otherwise.
  double get firstValue =>
      exercise.usesWeight ? first.topWeight : first.bestReps.toDouble();
  double get bestValue =>
      exercise.usesWeight ? best.topWeight : best.bestReps.toDouble();

  double get changePercent =>
      firstValue <= 0 ? 0 : (bestValue - firstValue) / firstValue * 100;
}

class WeekVolume {
  const WeekVolume(this.weekStart, this.volume, this.workouts, this.sets);
  final DateTime weekStart;
  final double volume;
  final int workouts;
  final int sets;
}

/// Training history, weekly log and strength analytics (completed sessions).
class ProgressProvider extends ChangeNotifier {
  ProgressProvider(this._repo);

  final TrainingRepository _repo;

  List<WorkoutSession> _sessions = []; // newest first
  final Map<DateTime, String> _notes = {};

  List<WorkoutSession> get sessions => List.unmodifiable(_sessions);

  Future<void> load() async {
    _sessions = await _repo.loadCompletedSessions();
    notifyListeners();
  }

  void clear() {
    _sessions = [];
    _notes.clear();
    notifyListeners();
  }

  // ── Weekly log ────────────────────────────────────────────────────────────

  List<WorkoutSession> sessionsInWeek(DateTime weekStart) {
    final end = addDays(weekStart, 7);
    return _sessions
        .where((s) =>
            !s.completedAt!.isBefore(weekStart) && s.completedAt!.isBefore(end))
        .toList();
  }

  /// Workout ids ('A', 'B', 'C') finished during the given week.
  Set<String> completedIdsInWeek(DateTime weekStart) =>
      sessionsInWeek(weekStart).map((s) => s.workoutId).toSet();

  String? notesFor(DateTime weekStart) => _notes[weekStart];

  Future<String> loadNotes(DateTime weekStart) async {
    final n = _notes[weekStart] ?? await _repo.loadWeeklyNotes(weekStart) ?? '';
    _notes[weekStart] = n;
    return n;
  }

  Future<void> saveNotes(DateTime weekStart, String notes) async {
    _notes[weekStart] = notes;
    await _repo.saveWeeklyNotes(weekStart, notes);
  }

  // ── Totals ────────────────────────────────────────────────────────────────

  int get totalWorkouts => _sessions.length;

  int get totalSets =>
      _sessions.fold(0, (sum, s) => sum + s.completedSets.length);

  double get totalVolume =>
      _sessions.fold(0.0, (sum, s) => sum + s.totalVolume);

  Duration get totalTime =>
      _sessions.fold(Duration.zero, (sum, s) => sum + s.duration);

  /// Consecutive weeks (ending this week or last) with at least one workout.
  int streakWeeks(DateTime currentWeekStart) {
    var streak = 0;
    var week = currentWeekStart;
    if (sessionsInWeek(week).isEmpty) {
      week = addDays(week, -7);
    }
    while (sessionsInWeek(week).isNotEmpty) {
      streak++;
      week = addDays(week, -7);
    }
    return streak;
  }

  List<WeekVolume> weeklyVolume(DateTime currentWeekStart, {int weeks = 8}) {
    return List.generate(weeks, (i) {
      final ws = addDays(currentWeekStart, -7 * (weeks - 1 - i));
      final inWeek = sessionsInWeek(ws);
      return WeekVolume(
        ws,
        inWeek.fold(0.0, (sum, s) => sum + s.totalVolume),
        inWeek.length,
        inWeek.fold(0, (sum, s) => sum + s.completedSets.length),
      );
    });
  }

  // ── Per-exercise ──────────────────────────────────────────────────────────

  /// Chronological best-set summary per session for one exercise.
  List<ExercisePoint> exerciseHistory(String exerciseId) {
    final points = <ExercisePoint>[];
    for (final s in _sessions.reversed) {
      final sets = s.completedSets
          .where((x) => x.exerciseId == exerciseId && (x.reps ?? 0) > 0)
          .toList();
      if (sets.isEmpty) continue;
      points.add(ExercisePoint(
        date: s.completedAt!,
        topWeight: sets.map((x) => x.weightKg ?? 0).reduce(math.max),
        bestReps: sets.map((x) => x.reps ?? 0).reduce(math.max),
        estimatedOneRepMax:
            sets.map((x) => x.estimatedOneRepMax).reduce(math.max),
      ));
    }
    return points;
  }

  /// Completed sets from the most recent session that included [exerciseId].
  List<SetLog> lastSetsFor(String exerciseId) {
    for (final s in _sessions) {
      final sets = s.completedSets
          .where((x) => x.exerciseId == exerciseId)
          .toList()
        ..sort((a, b) => a.setIndex.compareTo(b.setIndex));
      if (sets.isNotEmpty) return sets;
    }
    return const [];
  }

  List<StrengthImprovement> strengthImprovements() {
    final result = <StrengthImprovement>[];
    for (final ex in ExerciseLibrary.all) {
      final h = exerciseHistory(ex.id);
      if (h.isEmpty) continue;
      final best = h.reduce((a, b) {
        final av = ex.usesWeight ? a.topWeight : a.bestReps.toDouble();
        final bv = ex.usesWeight ? b.topWeight : b.bestReps.toDouble();
        return bv > av ? b : a;
      });
      result.add(StrengthImprovement(
          exercise: ex, first: h.first, best: best, sessions: h.length));
    }
    result.sort((a, b) => b.changePercent.compareTo(a.changePercent));
    return result;
  }

  /// Exercises in [session] whose best e1RM (or reps) beats every earlier
  /// session. Call after the session is included in history.
  List<Exercise> personalRecordsIn(WorkoutSession session) {
    final prs = <Exercise>[];
    final earlier =
        _sessions.where((s) => s.startedAt.isBefore(session.startedAt));
    final ids = session.completedSets.map((s) => s.exerciseId).toSet();
    for (final id in ids) {
      final ex = ExerciseLibrary.byId(id);
      double score(SetLog s) =>
          ex.usesWeight ? s.estimatedOneRepMax : (s.reps ?? 0).toDouble();
      final now = session.completedSets
          .where((s) => s.exerciseId == id)
          .map(score)
          .fold(0.0, math.max);
      final before = earlier
          .expand((s) => s.completedSets)
          .where((s) => s.exerciseId == id)
          .map(score)
          .fold(0.0, math.max);
      if (before > 0 && now > before) prs.add(ex);
    }
    return prs;
  }
}
