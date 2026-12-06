import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout_template.dart';
import '../providers/active_workout_provider.dart';
import 'active_workout_screen.dart';

/// Starts [template] (or resumes the current workout) and opens the logger.
Future<void> startOrResumeWorkout(
    BuildContext context, WorkoutTemplate template) async {
  final active = context.read<ActiveWorkoutProvider>();
  final nav = Navigator.of(context);

  if (active.hasActive && active.template?.id != template.id) {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Workout in progress'),
        content: Text(
          'You already have ${active.template!.name} in progress. '
          'Resume it, or discard it and start ${template.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: const Text('Discard & start new'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'resume'),
            child: const Text('Resume'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == 'discard') {
      await active.discard();
      await active.start(template);
    }
  } else if (!active.hasActive) {
    await active.start(template);
  }
  nav.push(ActiveWorkoutScreen.route());
}
