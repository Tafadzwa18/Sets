import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/programme.dart';
import '../providers/progress_provider.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'exercise_detail_screen.dart';
import 'session_detail_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressProvider>();
    final weekStart = startOfWeek(DateTime.now());
    final weeks = p.weeklyVolume(weekStart);
    final improvements = p.strengthImprovements();
    final hours = p.totalTime.inMinutes / 60;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Your progress',
              style: Theme.of(context).textTheme.headlineMedium),
          Text(DateFormat('EEEE, d MMM').format(DateTime.now()),
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.7,
            children: [
              StatTile(
                icon: Icons.schedule,
                label: 'Training time',
                value: '${hours.toStringAsFixed(1)} hrs',
                iconColor: AppColors.warning,
              ),
              StatTile(
                icon: Icons.scale_outlined,
                label: 'Total volume',
                value: formatVolume(p.totalVolume),
              ),
              StatTile(
                icon: Icons.calendar_today_outlined,
                label: 'Workouts',
                value: '${p.totalWorkouts}',
                iconColor: AppColors.info,
              ),
              StatTile(
                icon: Icons.trending_up,
                label: 'Total sets',
                value: '${p.totalSets}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text('Weekly volume',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    Text('Last 8 weeks',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 16),
                TrendLineChart(
                  values: weeks.map((w) => w.volume).toList(),
                  labels: weeks
                      .map((w) => DateFormat('d MMM').format(w.weekStart))
                      .toList(),
                  formatValue: formatVolume,
                ),
                const SizedBox(height: 12),
                _WeekDots(weeks: weeks),
              ],
            ),
          ),
          const SectionHeader('Strength improvements'),
          if (improvements.isEmpty)
            const _Empty(
              icon: Icons.fitness_center,
              text: 'Finish your first workout to start tracking strength.',
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final imp in improvements)
                    ListTile(
                      onTap: () => Navigator.of(context)
                          .push(ExerciseDetailScreen.route(imp.exercise)),
                      leading: ExerciseBadge(imp.exercise, size: 38),
                      title: Text(imp.exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        imp.exercise.usesWeight
                            ? '${formatKg(imp.first.topWeight)} → ${formatKg(imp.best.topWeight)}'
                            : '${imp.first.bestReps} → ${imp.best.bestReps}${imp.exercise.isTimed ? 's' : ' reps'}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: imp.changePercent > 0
                          ? Pill('+${imp.changePercent.round()}%',
                              icon: Icons.arrow_upward)
                          : const Pill('—', color: AppColors.textMuted),
                    ),
                ],
              ),
            ),
          const SectionHeader('Training history'),
          if (p.sessions.isEmpty)
            const _Empty(
              icon: Icons.history,
              text: 'Your completed workouts will appear here.',
            )
          else
            for (final s in p.sessions.take(30)) ...[
              AppCard(
                onTap: () =>
                    Navigator.of(context).push(SessionDetailScreen.route(s)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEE, d MMM').format(s.startedAt),
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${Programme.byId(s.workoutId).name} '
                            '(${Programme.byId(s.workoutId).focus})',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatVolume(s.totalVolume)} · '
                            '${s.completedSets.length} sets · '
                            '${s.duration.inMinutes} min',
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textMuted),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

/// Workouts-per-week strip under the volume chart (x/3 per week).
class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.weeks});
  final List<WeekVolume> weeks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Workouts / week',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const Spacer(),
        for (final w in weeks)
          Tooltip(
            message:
                '${DateFormat('d MMM').format(w.weekStart)}: ${w.workouts} workouts',
            child: Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(left: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: w.workouts >= 3
                    ? AppColors.accent
                    : w.workouts > 0
                        ? AppColors.accent.withValues(alpha: 0.35)
                        : AppColors.cardHigh,
              ),
              child: Text(
                '${w.workouts}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: w.workouts >= 3
                      ? Colors.black
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 36),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
