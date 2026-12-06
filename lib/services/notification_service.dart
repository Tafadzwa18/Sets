import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Thin wrapper around flutter_local_notifications for the rest timer.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  /// For tests: a subclass that overrides the public methods.
  @visibleForTesting
  NotificationService.forTesting();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _permissionAsked = false;

  /// Bumped by [cancelRest] so a schedule still awaiting the exact-alarm
  /// check doesn't land after it was cancelled.
  int _restGeneration = 0;

  static const _restId = 1001;

  static const _restChannel = AndroidNotificationDetails(
    'rest_timer',
    'Rest timer',
    channelDescription: 'Lets you know when your rest between sets is over',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
    playSound: true,
    enableVibration: true,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  /// Android 13+ runtime permission; asked once, the first time it's needed.
  Future<void> ensurePermission() async {
    if (!_ready || _permissionAsked) return;
    _permissionAsked = true;
    await _android?.requestNotificationsPermission();
  }

  static String _body(String? nextUp) =>
      nextUp == null ? 'Start your next set.' : 'Next up: $nextUp';

  Future<void> showRestFinished({String? nextUp}) async {
    if (!_ready) return;
    await _plugin.show(
      id: _restId,
      title: 'Rest over — time to lift 💪',
      body: _body(nextUp),
      notificationDetails: const NotificationDetails(android: _restChannel),
    );
  }

  /// Hands the "rest over" alert to the OS alarm manager so it fires at [at]
  /// even if Android freezes or kills the app while it's in the background.
  ///
  /// Uses an exact alarm when the user allows it (Android 12+ "Alarms &
  /// reminders"), otherwise an inexact one the OS may delay slightly.
  /// Returns true if the alert was scheduled.
  Future<bool> scheduleRestFinished(DateTime at, {String? nextUp}) async {
    if (!_ready) return false;
    final generation = ++_restGeneration;
    try {
      final exact = await _android?.canScheduleExactNotifications() ?? false;
      if (generation != _restGeneration) return false; // cancelled meanwhile
      await _plugin.zonedSchedule(
        id: _restId,
        title: 'Rest over — time to lift 💪',
        body: _body(nextUp),
        // Only the instant matters, so UTC avoids loading timezone data.
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: const NotificationDetails(android: _restChannel),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return true;
    } catch (e) {
      debugPrint('Could not schedule rest notification: $e');
      return false;
    }
  }

  /// Cancels a scheduled or showing rest alert.
  Future<void> cancelRest() async {
    if (!_ready) return;
    _restGeneration++;
    await _plugin.cancel(id: _restId);
  }
}
