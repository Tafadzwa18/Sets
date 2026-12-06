import 'package:flutter/foundation.dart';

import '../core/dates.dart';
import '../data/programme.dart';
import '../data/training_repository.dart';
import '../models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repo);

  final TrainingRepository _repo;

  UserProfile? _profile;
  bool _loaded = false;

  UserProfile? get profile => _profile;
  bool get isLoaded => _loaded;
  bool get isOnboarded => _profile != null;

  String get firstName {
    final n = _profile?.name.trim() ?? '';
    return n.isEmpty ? 'Athlete' : n.split(' ').first;
  }

  int get currentWeek => _profile == null
      ? 1
      : trainingWeek(_profile!.programmeStart, DateTime.now());

  bool get programmeFinished => currentWeek > Programme.lengthWeeks;

  Future<void> load() async {
    _profile = await _repo.loadProfile();
    _loaded = true;
    notifyListeners();
  }

  Future<void> save(UserProfile profile) async {
    await _repo.saveProfile(profile);
    _profile = profile;
    notifyListeners();
  }

  /// Creates the first user. Week 1 starts on the Monday of the current week,
  /// so a fresh install shows "Week 1 · 0/3 completed".
  Future<void> createFirstUser(UserProfile draft) =>
      save(draft.copyWith(programmeStart: startOfWeek(DateTime.now())));

  Future<void> restartProgramme() async {
    if (_profile == null) return;
    await save(_profile!.copyWith(programmeStart: startOfWeek(DateTime.now())));
  }

  void clear() {
    _profile = null;
    notifyListeners();
  }
}
