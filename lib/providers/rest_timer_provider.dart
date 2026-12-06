import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../services/notification_service.dart';

enum RestTimerStatus { idle, running, paused, finished }

/// Countdown between sets. Remaining time is derived from a wall-clock end
/// time, so it stays accurate if the app is backgrounded or the UI rebuilds.
///
/// Android freezes background apps within seconds, so the in-app ticker can't
/// be relied on to raise the "rest over" alert. When the app leaves the
/// foreground mid-rest the alert is scheduled with the OS instead, and that
/// schedule is cancelled when the app comes back.
class RestTimerProvider extends ChangeNotifier with WidgetsBindingObserver {
  RestTimerProvider({NotificationService? notifications})
      : _notifications = notifications ?? NotificationService.instance {
    final binding = WidgetsBinding.instance;
    _inForeground = binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  final NotificationService _notifications;

  RestTimerStatus _status = RestTimerStatus.idle;
  int _totalSeconds = 90;
  DateTime? _endsAt;
  int _pausedRemaining = 0;
  String? _nextUp;
  bool notificationsEnabled = true;
  Timer? _ticker;
  bool _inForeground = true;

  /// True while the OS holds a scheduled alert for the current rest.
  bool _scheduled = false;

  RestTimerStatus get status => _status;
  int get totalSeconds => _totalSeconds;
  String? get nextUp => _nextUp;
  bool get isActive =>
      _status == RestTimerStatus.running || _status == RestTimerStatus.paused;

  int get remainingSeconds {
    switch (_status) {
      case RestTimerStatus.running:
        final ms = _endsAt!.difference(DateTime.now()).inMilliseconds;
        return ms <= 0 ? 0 : (ms / 1000).ceil();
      case RestTimerStatus.paused:
        return _pausedRemaining;
      case RestTimerStatus.idle:
        return _totalSeconds;
      case RestTimerStatus.finished:
        return 0;
    }
  }

  double get progress =>
      _totalSeconds == 0 ? 0 : remainingSeconds / _totalSeconds;

  void start(int seconds, {String? nextUp}) {
    _totalSeconds = seconds;
    _nextUp = nextUp;
    _endsAt = DateTime.now().add(Duration(seconds: seconds));
    _status = RestTimerStatus.running;
    _cancelAlert();
    if (notificationsEnabled) _notifications.ensurePermission();
    _startTicker();
    if (!_inForeground) _scheduleAlert();
    notifyListeners();
  }

  void pause() {
    if (_status != RestTimerStatus.running) return;
    _pausedRemaining = remainingSeconds;
    _status = RestTimerStatus.paused;
    _ticker?.cancel();
    _cancelAlert();
    notifyListeners();
  }

  void resume() {
    if (_status != RestTimerStatus.paused) return;
    _endsAt = DateTime.now().add(Duration(seconds: _pausedRemaining));
    _status = RestTimerStatus.running;
    _startTicker();
    if (!_inForeground) _scheduleAlert();
    notifyListeners();
  }

  void adjust(int deltaSeconds) {
    if (_status == RestTimerStatus.running) {
      _endsAt = _endsAt!.add(Duration(seconds: deltaSeconds));
      _totalSeconds = (_totalSeconds + deltaSeconds).clamp(1, 3600);
      if (remainingSeconds <= 0) {
        _complete();
      } else if (_scheduled) {
        _scheduleAlert(); // move the OS alert to the new end time
      }
    } else if (_status == RestTimerStatus.paused) {
      _pausedRemaining = (_pausedRemaining + deltaSeconds).clamp(0, 3600);
      _totalSeconds = (_totalSeconds + deltaSeconds).clamp(1, 3600);
    }
    notifyListeners();
  }

  void skip() {
    _ticker?.cancel();
    _status = RestTimerStatus.idle;
    _cancelAlert();
    notifyListeners();
  }

  void dismiss() {
    _status = RestTimerStatus.idle;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (remainingSeconds <= 0) {
        _complete();
      } else {
        notifyListeners();
      }
    });
  }

  void _complete() {
    _ticker?.cancel();
    _status = RestTimerStatus.finished;
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    // If the OS already holds an alert for this moment, let it fire rather
    // than raising a duplicate.
    if (notificationsEnabled && !_inForeground && !_scheduled) {
      _notifications.showRestFinished(nextUp: _nextUp);
    }
    notifyListeners();
  }

  void _scheduleAlert() {
    if (!notificationsEnabled || _status != RestTimerStatus.running) return;
    _scheduled = true;
    _notifications
        .scheduleRestFinished(_endsAt!, nextUp: _nextUp)
        .then((ok) => _scheduled = _scheduled && ok);
  }

  void _cancelAlert() {
    _scheduled = false;
    _notifications.cancelRest();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _inForeground = true;
        // Back in the app: the in-app ticker takes over again. Also clears
        // an alert that already fired while the user was away.
        if (_scheduled) _cancelAlert();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_inForeground) {
          _inForeground = false;
          _scheduleAlert();
        }
      case AppLifecycleState.inactive:
        break; // e.g. notification shade pulled down: still visible
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }
}
