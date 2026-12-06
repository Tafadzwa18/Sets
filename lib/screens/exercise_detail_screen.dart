import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/programme.dart';
import '../models/exercise.dart';
import '../models/workout_template.dart';
import '../providers/progress_provider.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise, this.plan});

  final Exercise exercise;
  final PlannedExercise? plan;

  static Route<void> route(Exercise e, {PlannedExercise? plan}) =>
      MaterialPageRoute(
          builder: (_) => ExerciseDetailScreen(exercise: e, plan: plan));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(exercise.name),
          bottom: const TabBar(tabs: [Tab(text: 'About'), Tab(text: 'History')]),
        ),
        body: TabBarView(
          children: [
            _AboutTab(exercise: exercise),
            _HistoryTab(exercise: exercise),
          ],
        ),
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final inPlan = <(WorkoutTemplate, PlannedExercise)>[
      for (final w in Programme.workouts)
        for (final p in w.exercises)
          if (p.exerciseId == exercise.id) (w, p),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        _Demo(exercise: exercise),
        const SizedBox(height: 16),
        Text(exercise.summary,
            style: const TextStyle(
                height: 1.45, color: AppColors.textSecondary, fontSize: 15)),
        if (inPlan.isNotEmpty) ...[
          const SectionHeader('Sets & reps'),
          for (final (w, p) in inPlan)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Pill(w.name),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        p.prescription(timed: exercise.isTimed),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    const Icon(Icons.timer_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text('${p.restSeconds}s rest',
                        style:
                            const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
        const SectionHeader('Muscles worked'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _muscleRow('Primary', exercise.primaryMuscles, AppColors.accent),
              if (exercise.secondaryMuscles.isNotEmpty) ...[
                const SizedBox(height: 12),
                _muscleRow('Secondary', exercise.secondaryMuscles,
                    AppColors.textSecondary),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.handyman_outlined,
                      size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(exercise.equipment)),
                ],
              ),
            ],
          ),
        ),
        const SectionHeader('How to do it'),
        AppCard(child: NumberedList(exercise.instructions)),
        const SectionHeader('Coaching tips'),
        AppCard(child: NumberedList(exercise.tips, bullet: true)),
        const SectionHeader('Common mistakes'),
        AppCard(
          child: Column(
            children: [
              for (final m in exercise.mistakes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.close_rounded,
                          size: 20, color: AppColors.danger),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(m, style: const TextStyle(height: 1.4))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (exercise.easierOption != null) ...[
          const SectionHeader('Too hard right now?'),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.south_east, color: AppColors.info),
                const SizedBox(width: 10),
                Expanded(child: Text(exercise.easierOption!)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _muscleRow(String label, List<String> muscles, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final m in muscles) Pill(m, color: color)],
        ),
      ],
    );
  }
}

/// Icon-based demonstration card. Shows real media when [Exercise.demoAsset]
/// is provided.
class _Demo extends StatelessWidget {
  const _Demo({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    if (exercise.demoAsset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(exercise.demoAsset!, fit: BoxFit.cover),
      );
    }
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const RadialGradient(
          colors: [Color(0xFF1E3A26), Color(0xFF0E1310)],
          radius: 0.9,
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: Icon(exercise.icon, size: 84, color: AppColors.accent),
            ),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: Pill(exercise.group.label),
          ),
          Positioned(
            right: 14,
            bottom: 12,
            child: Text(
              '${exercise.instructions.length} steps',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final history = progress.exerciseHistory(exercise.id);

    if (history.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history, size: 48, color: AppColors.textMuted),
              SizedBox(height: 12),
              Text('No history yet',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              SizedBox(height: 4),
              Text('Log this exercise in a workout to see your progress here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    final weighted = exercise.usesWeight;
    final unit = exercise.isTimed ? 's' : ' reps';
    final values = history
        .map((p) => weighted ? p.topWeight : p.bestReps.toDouble())
        .toList();
    final labels =
        history.map((p) => DateFormat('d MMM').format(p.date)).toList();
    final bestWeight = history.map((p) => p.topWeight).reduce((a, b) => a > b ? a : b);
    final bestE1rm = history
        .map((p) => p.estimatedOneRepMax)
        .reduce((a, b) => a > b ? a : b);
    final bestReps =
        history.map((p) => p.bestReps).reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          children: [
            if (weighted) ...[
              Expanded(
                child: StatTile(
                    icon: Icons.emoji_events_outlined,
                    label: 'Heaviest',
                    value: formatKg(bestWeight),
                    iconColor: AppColors.warning),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                    icon: Icons.bolt,
                    label: 'Est. 1RM',
                    value: formatKg(bestE1rm)),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: StatTile(
                  icon: Icons.repeat,
                  label: exercise.isTimed ? 'Longest' : 'Most reps',
                  value: '$bestReps${exercise.isTimed ? 's' : ''}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(weighted ? 'Top set weight' : (exercise.isTimed ? 'Longest hold' : 'Best set reps'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${history.length} sessions',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 16),
              TrendLineChart(
                values: values,
                labels: labels,
                formatValue: (v) =>
                    weighted ? formatKg(v) : '${v.round()}$unit',
              ),
            ],
          ),
        ),
        const SectionHeader('Sessions'),
        for (final p in history.reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(DateFormat('EEE d MMM yyyy').format(p.date)),
                  ),
                  Text(
                    weighted
                        ? '${formatKg(p.topWeight)} × ${p.bestReps}'
                        : '${p.bestReps}$unit',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
