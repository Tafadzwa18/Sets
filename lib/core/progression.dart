import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../models/workout_template.dart';

class ProgressionHint {
  const ProgressionHint({
    required this.message,
    this.suggestedWeightKg,
    this.levelUp = false,
  });

  final String message;
  final double? suggestedWeightKg;

  /// True when the user earned a weight / difficulty increase.
  final bool levelUp;
}

/// Double-progression coach: work up to the top of the rep range on every
/// set, then add load and start again at the bottom of the range.
ProgressionHint suggestNext(
  Exercise exercise,
  PlannedExercise plan,
  List<SetLog> lastSets,
) {
  if (lastSets.isEmpty) {
    return ProgressionHint(
      message: switch (exercise.trackingType) {
        TrackingType.weightReps =>
          'First time: choose a weight you can lift for ${plan.repMin} clean reps.',
        TrackingType.reps =>
          'First time: do as many good reps as you can, up to ${plan.repMax}.',
        TrackingType.time =>
          'First time: hold with good form, aiming for ${plan.repMin}–${plan.repMax}s.',
      },
    );
  }

  final topWeight = lastSets
      .map((s) => s.weightKg ?? 0)
      .fold<double>(0, (a, b) => a > b ? a : b);
  final hitTop = lastSets.length >= plan.sets &&
      lastSets.every((s) => (s.reps ?? 0) >= plan.repMax);

  if (!hitTop) {
    return ProgressionHint(
      message: 'Beat last time: aim for one more rep on at least one set.',
      suggestedWeightKg: exercise.usesWeight ? topWeight : null,
    );
  }

  return switch (exercise.trackingType) {
    TrackingType.weightReps => ProgressionHint(
        message:
            'You hit ${plan.repMax} reps on every set — add ${_fmt(exercise.incrementKg)} kg today.',
        suggestedWeightKg: topWeight + exercise.incrementKg,
        levelUp: true,
      ),
    TrackingType.reps => ProgressionHint(
        message: exercise.easierOption != null
            ? 'Top of the range hit! Keep the reps strict, or try a harder variation.'
            : 'Top of the range hit! Slow the lowering down to make it harder.',
        levelUp: true,
      ),
    TrackingType.time => const ProgressionHint(
        message: 'Top of the range hit! Add 5 seconds to each hold.',
        levelUp: true,
      ),
  };
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
