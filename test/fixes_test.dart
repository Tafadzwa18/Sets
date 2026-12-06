import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sets/core/dates.dart';
import 'package:sets/data/programme.dart';
import 'package:sets/data/training_repository.dart';
import 'package:sets/models/user_profile.dart';
import 'package:sets/models/workout_session.dart';
import 'package:sets/providers/active_workout_provider.dart';
import 'package:sets/providers/progress_provider.dart';
import 'package:sets/providers/rest_timer_provider.dart';
import 'package:sets/services/notification_service.dart';

/// In-memory repository. [createDelay] lets a test hold createSession open.
class FakeRepo implements TrainingRepository {
  final sessions = <int, WorkoutSession>{};
  int createCalls = 0;
  int completeCalls = 0;
  Completer<void>? createDelay;
  var _nextId = 1;

  @override
  Future<WorkoutSession> createSession(WorkoutSession s) async {
    createCalls++;
    if (createDelay != null) await createDelay!.future;
    s.id = _nextId++;
    for (final set in s.sets) {
      set.id = _nextId++;
    }
    sessions[s.id!] = s;
    return s;
  }

  @override
  Future<void> completeSession(WorkoutSession s) async {
    completeCalls++;
    sessions[s.id!] = s;
  }

  @override
  Future<SetLog> saveSet(SetLog set) async => set..id ??= _nextId++;
  @override
  Future<WorkoutSession?> loadActiveSession() async => null;
  @override
  Future<List<WorkoutSession>> loadCompletedSessions() async =>
      sessions.values.where((s) => s.isCompleted).toList();
  @override
  Future<void> deleteSession(int id) async => sessions.remove(id);
  @override
  Future<void> deleteSet(int id) async {}
  @override
  Future<void> updateSession(WorkoutSession s) async {}
  @override
  Future<UserProfile?> loadProfile() async => null;
  @override
  Future<void> saveProfile(UserProfile p) async {}
  @override
  Future<String?> loadWeeklyNotes(DateTime w) async => null;
  @override
  Future<void> saveWeeklyNotes(DateTime w, String n) async {}
  @override
  Future<void> resetAll() async {}
}

class FakeNotifications extends NotificationService {
  FakeNotifications() : super.forTesting();
  final log = <String>[];

  @override
  Future<void> ensurePermission() async {}
  @override
  Future<bool> scheduleRestFinished(DateTime at, {String? nextUp}) async {
    log.add('schedule');
    return true;
  }

  @override
  Future<void> cancelRest() async => log.add('cancel');
  @override
  Future<void> showRestFinished({String? nextUp}) async => log.add('show');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('dates are calendar-safe', () {
    test('startOfWeek is Monday midnight for every day over two years', () {
      // Spans both DST transitions in zones that have them.
      for (var d = DateTime(2026, 1, 1); d.year < 2028; d = addDays(d, 1)) {
        final w = startOfWeek(d);
        expect(w.weekday, DateTime.monday, reason: '$d');
        expect([w.hour, w.minute], [0, 0], reason: '$d');
        expect(daysBetween(w, d), d.weekday - 1, reason: '$d');
        final prev = addDays(w, -7);
        expect(prev.weekday, DateTime.monday, reason: '$d');
        expect(prev.hour, 0, reason: '$d');
      }
    });

    test('trainingWeek advances exactly on each Monday', () {
      final start = DateTime(2026, 1, 5); // Monday
      for (var i = 0; i < 730; i++) {
        expect(trainingWeek(start, addDays(start, i)), i ~/ 7 + 1,
            reason: 'day $i');
      }
    });

    test('addDays handles month and year ends', () {
      expect(addDays(DateTime(2026, 12, 28), 7), DateTime(2027, 1, 4));
      expect(addDays(DateTime(2027, 3, 1), -1), DateTime(2027, 2, 28));
    });
  });

  group('ActiveWorkoutProvider', () {
    late FakeRepo repo;
    late ActiveWorkoutProvider active;

    setUp(() {
      repo = FakeRepo();
      active = ActiveWorkoutProvider(repo, ProgressProvider(repo));
    });

    test('a double tap on Start creates only one session', () async {
      repo.createDelay = Completer();
      final a = active.start(Programme.workoutA);
      final b = active.start(Programme.workoutA);
      repo.createDelay!.complete();
      await Future.wait([a, b]);
      expect(repo.createCalls, 1);
      expect(active.hasActive, isTrue);
    });

    test('finish saves once and keeps only ticked sets', () async {
      await active.start(Programme.workoutA);
      final first = active.session!.sets.first..reps = 10;
      await active.toggleComplete(first);

      final done = await active.finish(notes: 'good');
      expect(repo.completeCalls, 1);
      expect(done!.sets, [first]);
      expect(done.isCompleted, isTrue);
      expect(repo.sessions[done.id]!.sets, [first]);
      expect(active.hasActive, isFalse);
    });
  });

  group('RestTimerProvider background alert', () {
    late FakeNotifications n;
    late RestTimerProvider timer;

    setUp(() {
      n = FakeNotifications();
      timer = RestTimerProvider(notifications: n);
    });
    tearDown(() => timer.dispose());

    test('schedules with the OS when backgrounded, cancels on return', () {
      timer.start(90);
      n.log.clear();
      timer.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(n.log, isEmpty, reason: 'shade pulled down: still visible');
      timer.didChangeAppLifecycleState(AppLifecycleState.hidden);
      timer.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(n.log, ['schedule']);
      timer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(n.log, ['schedule', 'cancel']);
    });

    test('nothing is scheduled when idle or notifications are off', () {
      timer.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(n.log, isEmpty);
      timer.didChangeAppLifecycleState(AppLifecycleState.resumed);
      timer.notificationsEnabled = false;
      timer.start(90);
      n.log.clear();
      timer.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(n.log, isEmpty);
    });

    test('skip cancels a scheduled alert; adjust reschedules it', () {
      timer.start(90);
      timer.didChangeAppLifecycleState(AppLifecycleState.paused);
      n.log.clear();
      timer.adjust(15);
      expect(n.log, ['schedule']);
      timer.skip();
      expect(n.log, ['schedule', 'cancel']);
    });
  });
}
