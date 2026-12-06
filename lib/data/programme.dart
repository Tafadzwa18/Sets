import '../models/workout_template.dart';

/// The Version 1 beginner programme: 3 full-body sessions per week
/// (Monday / Wednesday / Friday) run for an initial 8 weeks.
class Programme {
  Programme._();

  static const name = 'Beginner Full-Body';
  static const lengthWeeks = 8;

  static const workoutA = WorkoutTemplate(
    id: 'A',
    name: 'Workout A',
    weekday: DateTime.monday,
    focus: 'Squat · Push · Pull',
    estimatedMinutes: 45,
    exercises: [
      PlannedExercise(exerciseId: 'goblet_squat', sets: 3, repMin: 8, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'db_bench_press', sets: 3, repMin: 8, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'seated_cable_row', sets: 3, repMin: 10, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'db_shoulder_press', sets: 2, repMin: 10, repMax: 12, restSeconds: 60),
      PlannedExercise(exerciseId: 'plank', sets: 3, repMin: 20, repMax: 30, restSeconds: 45),
    ],
  );

  static const workoutB = WorkoutTemplate(
    id: 'B',
    name: 'Workout B',
    weekday: DateTime.wednesday,
    focus: 'Hinge · Pull · Incline push',
    estimatedMinutes: 45,
    exercises: [
      PlannedExercise(exerciseId: 'romanian_deadlift', sets: 3, repMin: 8, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'lat_pulldown', sets: 3, repMin: 10, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'incline_db_press', sets: 3, repMin: 8, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'split_squat', sets: 2, repMin: 8, repMax: 10, restSeconds: 60, note: 'each leg'),
      PlannedExercise(exerciseId: 'dead_bug', sets: 3, repMin: 6, repMax: 8, restSeconds: 45, note: 'each side'),
    ],
  );

  static const workoutC = WorkoutTemplate(
    id: 'C',
    name: 'Workout C',
    weekday: DateTime.friday,
    focus: 'Legs · Row · Arms',
    estimatedMinutes: 50,
    exercises: [
      PlannedExercise(exerciseId: 'leg_press', sets: 3, repMin: 10, repMax: 12, restSeconds: 90),
      PlannedExercise(exerciseId: 'one_arm_db_row', sets: 3, repMin: 10, repMax: 12, restSeconds: 60, note: 'each arm'),
      PlannedExercise(exerciseId: 'push_up', sets: 3, repMin: 6, repMax: 12, restSeconds: 60),
      PlannedExercise(exerciseId: 'glute_bridge', sets: 3, repMin: 12, repMax: 15, restSeconds: 60),
      PlannedExercise(exerciseId: 'db_curl', sets: 2, repMin: 10, repMax: 12, restSeconds: 45),
      PlannedExercise(exerciseId: 'triceps_pushdown', sets: 2, repMin: 10, repMax: 12, restSeconds: 45),
    ],
  );

  static const workouts = [workoutA, workoutB, workoutC];

  static WorkoutTemplate byId(String id) =>
      workouts.firstWhere((w) => w.id == id);

  /// Scheduled workout for [weekday], or null on rest days.
  static WorkoutTemplate? forWeekday(int weekday) {
    for (final w in workouts) {
      if (w.weekday == weekday) return w;
    }
    return null;
  }

  /// Next scheduled workout strictly after [weekday] (wraps to next week).
  static WorkoutTemplate nextAfter(int weekday) {
    for (final w in workouts) {
      if (w.weekday > weekday) return w;
    }
    return workouts.first;
  }

  static const warmUp = [
    '5 minutes of easy cardio (bike, rower or brisk walk).',
    '10 bodyweight squats, 10 hip hinges, 10 arm circles each way.',
    '1–2 light warm-up sets of your first exercise before working sets.',
  ];

  static const progressionRule =
      'Use double progression: pick a weight you can lift for the bottom of '
      'the rep range with good form. Each session try to add a rep. Once you '
      'hit the top of the range on every set, increase the weight next time '
      '(+2.5 kg on dumbbells and cables, +5 kg on the leg press) and build '
      'back up. SETS suggests this for you automatically.';

  // From the user's programme notes — "8. Important beginner rules".
  static const beginnerRules = [
    'Never sacrifice technique to lift heavier weights.',
    "Don't train the same muscles intensely every day.",
    'Get 7–9 hours of sleep.',
    'Drink water throughout the day.',
    "Don't compare your progress with experienced gym members.",
    'Take rest days seriously.',
    'Stop an exercise if you experience sharp pain, and seek appropriate guidance.',
  ];

  static const recommendation =
      'Stick to this programme for the initial eight weeks before considering '
      "a more advanced routine. You don't need a complicated bodybuilding "
      'split or expensive supplements to make meaningful progress.';

  static const firstObjective =
      'Your first objective is to establish a consistent training habit, '
      'learn the fundamental movements and progressively develop strength.';

  static const instructorTip =
      'Ask a gym instructor to demonstrate your squats, Romanian deadlifts, '
      'dumbbell presses and rows during your first sessions. Learning these '
      'movements properly will give you a much better foundation for future '
      'training.';
}
