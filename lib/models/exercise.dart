import 'package:flutter/material.dart';

/// How a set of this exercise is measured.
enum TrackingType {
  /// Load in kg + repetitions (e.g. goblet squat).
  weightReps,

  /// Repetitions only (e.g. push-up).
  reps,

  /// Duration in seconds (e.g. plank). Stored in the `reps` column.
  time,
}

enum MuscleGroup {
  legs('Legs'),
  glutes('Glutes'),
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  arms('Arms'),
  core('Core');

  const MuscleGroup(this.label);
  final String label;
}

/// Static exercise library entry. Shipped with the app so it works offline.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.group,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    required this.trackingType,
    required this.icon,
    required this.summary,
    required this.instructions,
    required this.tips,
    required this.mistakes,
    this.easierOption,
    this.demoAsset,
    this.incrementKg = 2.5,
  });

  /// Load to add once the top of the rep range is reached on every set.
  final double incrementKg;

  final String id;
  final String name;
  final MuscleGroup group;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final TrackingType trackingType;
  final IconData icon;
  final String summary;
  final List<String> instructions;
  final List<String> tips;
  final List<String> mistakes;
  final String? easierOption;

  /// Optional image/GIF path under ASSETS/. When null, the library shows the
  /// icon-based demonstration card instead. Drop media in later and set this.
  final String? demoAsset;

  bool get usesWeight => trackingType == TrackingType.weightReps;
  bool get isTimed => trackingType == TrackingType.time;
}
