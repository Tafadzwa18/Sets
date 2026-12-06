# SETS — beginner-friendly fitness companion

Flutter (Android) app: a 3-day full-body programme, guided sets and reps, set
logging with a rest timer, progress charts and a basic nutrition guide. Fully
offline (SQLite).

## Run

```sh
flutter pub get
flutter run          # Android device / emulator
flutter test
```

## Version 1 features

| Module | Where |
|---|---|
| Dashboard — today's workout, weekly training log (x/3, week N), training notes, copy weekly progress | `lib/screens/dashboard_screen.dart` |
| Workout plans — Mon A / Wed B / Fri C, warm-up, progression rule, beginner rules, recommendation | `lib/screens/plan_screen.dart`, `lib/data/programme.dart` |
| Exercise library — instructions, muscles, equipment, tips, mistakes, sets/reps, history chart | `lib/screens/library_screen.dart`, `exercise_detail_screen.dart`, `lib/data/exercise_library.dart` |
| Active workout — log kg/reps, tick sets, previous-session column, double-progression hints | `lib/screens/active_workout_screen.dart` |
| Rest timer — auto-starts on set completion, ±15s, skip, notification when app is backgrounded | `lib/providers/rest_timer_provider.dart`, `rest_timer_screen.dart` |
| Progress — totals, weekly volume chart, strength improvements, history | `lib/screens/progress_screen.dart` |
| Nutrition — protein target (1.6–2.2 g/kg), water, maintenance kcal, meals, protein foods | `lib/screens/nutrition_screen.dart` |
| Profile — height, weight, age, goal, rest default, restart programme, reset data | `lib/screens/profile_screen.dart` |

## Architecture

```
lib/
  core/        theme, dates/formatting, progression logic, ids
  data/        static content (programme, exercises, nutrition), SQLite db, repository
  models/      Exercise, WorkoutTemplate, WorkoutSession, SetLog, UserProfile
  providers/   Provider ChangeNotifiers (profile, progress, active workout, rest timer)
  services/    local notifications
  screens/     one file per screen
  widgets/     shared UI (cards, charts, profile form)
```

- **State:** `provider`. **DB:** `sqflite`. **Charts:** `fl_chart`.
  **Notifications:** `flutter_local_notifications`.
- Static content (exercises, programme) ships in Dart so it's always offline;
  SQLite holds user data only (`profile`, `sessions`, `set_logs`, `weekly_notes`).
- An in-progress workout is persisted after every change and resumed on launch.

## Neon (PostgreSQL) sync — planned

V1 is offline-only. The groundwork for sync is in place:

- Every synced row has a `uuid` and an `updated_at` (UTC) column.
- Providers depend on the `TrainingRepository` interface, not SQLite directly.

Next step: a small API (e.g. Dart Shelf or a serverless function) in front of
Neon — the app must never hold database credentials — and a
`SyncingTrainingRepository` that wraps the SQLite one and pushes/pulls rows by
`uuid` with last-write-wins on `updated_at`. Deletions will need tombstones
(a `deleted_at` column) before sync ships.

## Adding exercise demo media

Put an image/GIF in `ASSETS/`, register it in `pubspec.yaml`, and set
`demoAsset:` on the exercise in `lib/data/exercise_library.dart`. The detail
screen shows it in place of the icon card.
