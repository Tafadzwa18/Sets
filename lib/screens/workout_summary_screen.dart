import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/programme.dart';
import '../models/workout_session.dart';
import '../providers/progress_provider.dart';
import '../widgets/common.dart';
import 'session_detail_screen.dart';

class WorkoutSummaryScreen extends StatelessWidget {
  const WorkoutSummaryScreen({super.key, required this.session});
  final WorkoutSession session;

  static Route<void> route(WorkoutSession s) =>
      MaterialPageRoute(builder: (_) => WorkoutSummaryScreen(session: s));

  @override
  Widget build(BuildContext context) {
    final progress = context.read<ProgressProvider>();
    final prs = progress.personalRecordsIn(session);
    final weekDone = progress
        .completedIdsInWeek(startOfWeek(DateTime.now()))
        .length;
    final template = Programme.byId(session.workoutId);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Center(child: SetsLogo(size: 110)),
            const SizedBox(height: 20),
            Text('${template.name} complete!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '$weekDone/${Programme.workouts.length} workouts done this week',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.accent, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                      icon: Icons.timer_outlined,
                      label: 'Duration',
                      value: '${session.duration.inMinutes} min'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                      icon: Icons.check_circle_outline,
                      label: 'Sets',
                      value: '${session.completedSets.length}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                      icon: Icons.scale_outlined,
                      label: 'Volume',
                      value: formatVolume(session.totalVolume)),
                ),
              ],
            ),
            if (prs.isNotEmpty) ...[
              const SectionHeader('New personal records 🏆'),
              AppCard(
                highlight: true,
                child: Column(
                  children: [
                    for (final e in prs)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events,
                                color: AppColors.warning),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(e.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SectionHeader('Recovery reminder'),
            const AppCard(
              child: Text(
                'Drink water, eat a protein-rich meal in the next few hours, '
                'and aim for 7–9 hours of sleep tonight. Rest days are when '
                'you actually get stronger.',
                style: TextStyle(height: 1.45),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context)
                  .pushReplacement(SessionDetailScreen.route(session)),
              child: const Text('View full log'),
            ),
          ],
        ),
      ),
    );
  }
}
