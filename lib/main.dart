import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/training_repository.dart';
import 'providers/active_workout_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/rest_timer_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting();
  await NotificationService.instance.init();

  final db = await AppDatabase.open();
  final TrainingRepository repo = SqliteTrainingRepository(db);

  final profile = ProfileProvider(repo);
  final progress = ProgressProvider(repo);
  final active = ActiveWorkoutProvider(repo, progress);
  final timer = RestTimerProvider();

  await profile.load();
  await progress.load();
  await active.loadActive();
  timer.notificationsEnabled = profile.profile?.notificationsEnabled ?? true;

  runApp(
    MultiProvider(
      providers: [
        Provider<TrainingRepository>.value(value: repo),
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider.value(value: progress),
        ChangeNotifierProvider.value(value: active),
        ChangeNotifierProvider.value(value: timer),
      ],
      child: const SetsApp(),
    ),
  );
}
