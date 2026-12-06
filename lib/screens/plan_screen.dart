import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/exercise_library.dart';
import '../data/programme.dart';
import '../models/workout_template.dart';
import '../providers/profile_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/common.dart';
import 'workout_detail_screen.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final week = context.watch<ProfileProvider>().currentWeek;
    final done = context
        .watch<ProgressProvider>()
        .completedIdsInWeek(startOfWeek(DateTime.now()));
    final weekValue = (week.clamp(1, Programme.lengthWeeks)) /
        Programme.lengthWeeks;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Workout plan',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          AppCard(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Programme.name,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text(
                  '3 full-body sessions per week · Monday, Wednesday, Friday',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      week > Programme.lengthWeeks
                          ? 'Programme complete!'
                          : 'Week $week of ${Programme.lengthWeeks}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text('${(weekValue * 100).round()}%',
                        style: const TextStyle(color: AppColors.accent)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: weekValue,
                    minHeight: 8,
                    backgroundColor: AppColors.cardHigh,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Weekly routine'),
          for (final w in Programme.workouts) ...[
            _WorkoutCard(workout: w, done: done.contains(w.id)),
            const SizedBox(height: 12),
          ],
          const SectionHeader('Before every workout'),
          AppCard(child: NumberedList(Programme.warmUp)),
          const SectionHeader('How to progress'),
          const AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.trending_up, color: AppColors.accent),
                SizedBox(width: 12),
                Expanded(
                  child: Text(Programme.progressionRule,
                      style: TextStyle(height: 1.45)),
                ),
              ],
            ),
          ),
          const SectionHeader('Important beginner rules'),
          AppCard(child: NumberedList(Programme.beginnerRules)),
          const SectionHeader('My recommendation'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(Programme.recommendation,
                    style: TextStyle(height: 1.45)),
                const SizedBox(height: 12),
                const Text(Programme.firstObjective,
                    style: TextStyle(
                        height: 1.45, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.info.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.support_agent, color: AppColors.info),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: 'One additional thing: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: Programme.instructorTip),
                          ]),
                          style: TextStyle(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.workout, required this.done});

  final WorkoutTemplate workout;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () =>
          Navigator.of(context).push(WorkoutDetailScreen.route(workout)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(workout.id,
                    style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${workout.dayName}: ${workout.name}',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(workout.focus,
                        style:
                            const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (done) const Pill('Done', icon: Icons.check),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in workout.exercises)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 6, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(child: Text(ExerciseLibrary.byId(p.exerciseId).name)),
                  Text(
                    p.prescription(
                        timed: ExerciseLibrary.byId(p.exerciseId).isTimed),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
