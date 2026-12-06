import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/exercise_library.dart';
import '../data/programme.dart';
import '../models/workout_session.dart';
import '../widgets/common.dart';

class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.session});
  final WorkoutSession session;

  static Route<void> route(WorkoutSession s) =>
      MaterialPageRoute(builder: (_) => SessionDetailScreen(session: s));

  @override
  Widget build(BuildContext context) {
    final template = Programme.byId(session.workoutId);
    final byExercise = <String, List<SetLog>>{};
    for (final s in session.completedSets) {
      byExercise.putIfAbsent(s.exerciseId, () => []).add(s);
    }

    return Scaffold(
      appBar: AppBar(title: Text(template.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            DateFormat('EEEE d MMMM yyyy · HH:mm').format(session.startedAt),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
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
          if (session.notes != null) ...[
            const SectionHeader('Notes'),
            AppCard(child: Text(session.notes!)),
          ],
          const SectionHeader('Exercises'),
          for (final entry in byExercise.entries) ...[
            Builder(builder: (_) {
              final ex = ExerciseLibrary.byId(entry.key);
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ExerciseBadge(ex, size: 36),
                        const SizedBox(width: 10),
                        Text(ex.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final s in entry.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text('Set ${s.setIndex + 1}',
                                  style: const TextStyle(
                                      color: AppColors.textMuted)),
                            ),
                            Text(
                              ex.usesWeight
                                  ? '${formatKg(s.weightKg)} × ${s.reps}'
                                  : '${s.reps}${ex.isTimed ? 's' : ' reps'}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
