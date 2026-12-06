import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/exercise_library.dart';
import '../data/programme.dart';
import '../models/workout_template.dart';
import '../providers/active_workout_provider.dart';
import '../widgets/common.dart';
import 'exercise_detail_screen.dart';
import 'workout_launcher.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({super.key, required this.workout});

  final WorkoutTemplate workout;

  static Route<void> route(WorkoutTemplate w) =>
      MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: w));

  @override
  Widget build(BuildContext context) {
    final active = context.watch<ActiveWorkoutProvider>();
    final isActive = active.template?.id == workout.id;

    return Scaffold(
      appBar: AppBar(title: Text('${workout.dayName} · ${workout.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Text(workout.focus,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                    icon: Icons.list_alt,
                    label: 'Exercises',
                    value: '${workout.exercises.length}'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: Icons.repeat,
                    label: 'Sets',
                    value: '${workout.totalSets}'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: Icons.schedule,
                    label: 'Minutes',
                    value: '~${workout.estimatedMinutes}'),
              ),
            ],
          ),
          const SectionHeader('Warm-up'),
          AppCard(child: NumberedList(Programme.warmUp, bullet: true)),
          const SectionHeader('Exercises'),
          for (var i = 0; i < workout.exercises.length; i++) ...[
            _PlannedTile(index: i, plan: workout.exercises[i]),
            const SizedBox(height: 10),
          ],
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => startOrResumeWorkout(context, workout),
            icon: Icon(isActive ? Icons.play_arrow : Icons.bolt_rounded),
            label: Text(isActive ? 'Resume workout' : 'Start ${workout.name}'),
          ),
        ),
      ),
    );
  }
}

class _PlannedTile extends StatelessWidget {
  const _PlannedTile({required this.index, required this.plan});

  final int index;
  final PlannedExercise plan;

  @override
  Widget build(BuildContext context) {
    final ex = ExerciseLibrary.byId(plan.exerciseId);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context)
          .push(ExerciseDetailScreen.route(ex, plan: plan)),
      child: Row(
        children: [
          ExerciseBadge(ex),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${index + 1}. ${ex.name}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  '${plan.prescription(timed: ex.isTimed)} · rest ${plan.restSeconds}s',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
