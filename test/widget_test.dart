import 'package:flutter_test/flutter_test.dart';
import 'package:sets/core/dates.dart';
import 'package:sets/core/progression.dart';
import 'package:sets/data/exercise_library.dart';
import 'package:sets/data/programme.dart';
import 'package:sets/models/workout_session.dart';
import 'package:sets/models/workout_template.dart';

SetLog _set(int i, double? kg, int reps) => SetLog(
      sessionId: 1,
      exerciseId: 'x',
      setIndex: i,
      weightKg: kg,
      reps: reps,
      completed: true,
    );

void main() {
  group('dates', () {
    test('startOfWeek returns Monday', () {
      // Sunday 6 Dec 2026 -> Monday 30 Nov 2026
      expect(startOfWeek(DateTime(2026, 12, 6, 15)), DateTime(2026, 11, 30));
      expect(startOfWeek(DateTime(2026, 11, 30)), DateTime(2026, 11, 30));
    });

    test('trainingWeek starts at 1 and advances on Mondays', () {
      final start = DateTime(2026, 11, 30);
      expect(trainingWeek(start, DateTime(2026, 11, 30)), 1);
      expect(trainingWeek(start, DateTime(2026, 12, 6)), 1);
      expect(trainingWeek(start, DateTime(2026, 12, 7)), 2);
      expect(trainingWeek(start, DateTime(2027, 1, 25)), 9);
    });
  });

  group('programme', () {
    test('Mon/Wed/Fri map to A/B/C and every exercise exists', () {
      expect(Programme.forWeekday(DateTime.monday)!.id, 'A');
      expect(Programme.forWeekday(DateTime.wednesday)!.id, 'B');
      expect(Programme.forWeekday(DateTime.friday)!.id, 'C');
      expect(Programme.forWeekday(DateTime.tuesday), isNull);
      for (final w in Programme.workouts) {
        for (final e in w.exercises) {
          expect(() => ExerciseLibrary.byId(e.exerciseId), returnsNormally);
        }
      }
    });

    test('nextAfter wraps to Monday', () {
      expect(Programme.nextAfter(DateTime.saturday).id, 'A');
      expect(Programme.nextAfter(DateTime.monday).id, 'B');
    });
  });

  group('progression', () {
    final squat = ExerciseLibrary.byId('goblet_squat');
    const plan = PlannedExercise(
        exerciseId: 'goblet_squat', sets: 3, repMin: 8, repMax: 12, restSeconds: 90);

    test('first time gives no weight suggestion', () {
      final h = suggestNext(squat, plan, const []);
      expect(h.suggestedWeightKg, isNull);
      expect(h.levelUp, isFalse);
    });

    test('keeps weight until top of range on all sets', () {
      final h = suggestNext(
          squat, plan, [_set(0, 12, 12), _set(1, 12, 11), _set(2, 12, 10)]);
      expect(h.suggestedWeightKg, 12);
      expect(h.levelUp, isFalse);
    });

    test('adds increment when every set hits top of range', () {
      final h = suggestNext(
          squat, plan, [_set(0, 12, 12), _set(1, 12, 12), _set(2, 12, 12)]);
      expect(h.suggestedWeightKg, 14.5);
      expect(h.levelUp, isTrue);
    });
  });

  test('Epley e1RM', () {
    expect(_set(0, 100, 1).estimatedOneRepMax, 100);
    expect(_set(0, 60, 10).estimatedOneRepMax, closeTo(80, 0.01));
    expect(_set(0, null, 10).estimatedOneRepMax, 0);
  });
}
