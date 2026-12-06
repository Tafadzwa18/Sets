/// One exercise prescription inside a workout (e.g. 3 × 8–12, rest 90s).
class PlannedExercise {
  const PlannedExercise({
    required this.exerciseId,
    required this.sets,
    required this.repMin,
    required this.repMax,
    required this.restSeconds,
    this.note,
  });

  final String exerciseId;
  final int sets;
  final int repMin;
  final int repMax;
  final int restSeconds;
  final String? note;

  String repRange({bool timed = false}) {
    final unit = timed ? 's' : '';
    if (repMin == repMax) return '$repMin$unit';
    return '$repMin–$repMax$unit';
  }

  String prescription({bool timed = false}) =>
      '$sets × ${repRange(timed: timed)}${note != null ? ' $note' : ''}';
}

/// A fixed programme day: Workout A / B / C.
class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.weekday,
    required this.focus,
    required this.estimatedMinutes,
    required this.exercises,
  });

  /// 'A', 'B' or 'C'.
  final String id;
  final String name;

  /// [DateTime.monday], [DateTime.wednesday] or [DateTime.friday].
  final int weekday;
  final String focus;
  final int estimatedMinutes;
  final List<PlannedExercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets);

  String get dayName => const {
        DateTime.monday: 'Monday',
        DateTime.tuesday: 'Tuesday',
        DateTime.wednesday: 'Wednesday',
        DateTime.thursday: 'Thursday',
        DateTime.friday: 'Friday',
        DateTime.saturday: 'Saturday',
        DateTime.sunday: 'Sunday',
      }[weekday]!;
}
