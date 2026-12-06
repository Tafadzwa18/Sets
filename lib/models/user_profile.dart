enum Sex {
  male('Male'),
  female('Female'),
  unspecified('Prefer not to say');

  const Sex(this.label);
  final String label;
}

enum TrainingGoal {
  buildMuscle('Build muscle'),
  getStronger('Get stronger'),
  loseFat('Lose body fat'),
  generalFitness('General fitness');

  const TrainingGoal(this.label);
  final String label;
}

enum Experience {
  newcomer('Brand new'),
  someExperience('Some experience'),
  returning('Returning after a break');

  const Experience(this.label);
  final String label;
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.programmeStart,
    this.heightCm,
    this.weightKg,
    this.age,
    this.sex = Sex.unspecified,
    this.goal = TrainingGoal.buildMuscle,
    this.experience = Experience.newcomer,
    this.defaultRestSeconds = 90,
    this.notificationsEnabled = true,
  });

  final String name;
  final double? heightCm;
  final double? weightKg;
  final int? age;
  final Sex sex;
  final TrainingGoal goal;
  final Experience experience;

  /// Monday of the week the programme started (date only).
  final DateTime programmeStart;
  final int defaultRestSeconds;
  final bool notificationsEnabled;

  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm! <= 0) return null;
    final m = heightCm! / 100;
    return weightKg! / (m * m);
  }

  UserProfile copyWith({
    String? name,
    double? heightCm,
    double? weightKg,
    int? age,
    Sex? sex,
    TrainingGoal? goal,
    Experience? experience,
    DateTime? programmeStart,
    int? defaultRestSeconds,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      goal: goal ?? this.goal,
      experience: experience ?? this.experience,
      programmeStart: programmeStart ?? this.programmeStart,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, Object?> toMap() => {
        'id': 1,
        'name': name,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'age': age,
        'sex': sex.name,
        'goal': goal.name,
        'experience': experience.name,
        'programme_start': _dateOnly(programmeStart),
        'default_rest_seconds': defaultRestSeconds,
        'notifications_enabled': notificationsEnabled ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, Object?> m) => UserProfile(
        name: m['name'] as String,
        heightCm: (m['height_cm'] as num?)?.toDouble(),
        weightKg: (m['weight_kg'] as num?)?.toDouble(),
        age: m['age'] as int?,
        sex: Sex.values.byName(m['sex'] as String),
        goal: TrainingGoal.values.byName(m['goal'] as String),
        experience: Experience.values.byName(m['experience'] as String),
        programmeStart: DateTime.parse(m['programme_start'] as String),
        defaultRestSeconds: m['default_rest_seconds'] as int,
        notificationsEnabled: (m['notifications_enabled'] as int) == 1,
      );

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
