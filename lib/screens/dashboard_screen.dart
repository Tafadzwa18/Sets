import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../core/dates.dart';
import '../core/theme.dart';
import '../data/programme.dart';
import '../models/workout_template.dart';
import '../providers/active_workout_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';
import 'rest_timer_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_launcher.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final progress = context.watch<ProgressProvider>();
    final weekStart = startOfWeek(DateTime.now());
    final done = progress.completedIdsInWeek(weekStart);
    final weekSessions = progress.sessionsInWeek(weekStart);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _Header(name: profile.firstName),
          const SizedBox(height: 20),
          _TodayCard(completedIds: done),
          const SectionHeader('Weekly training log'),
          _WeeklyLog(
            week: profile.currentWeek,
            completedIds: done,
            streak: progress.streakWeeks(weekStart),
          ),
          const SizedBox(height: 12),
          _TrainingNotes(
            weekStart: weekStart,
            week: profile.currentWeek,
            completedIds: done,
          ),
          const SectionHeader('This week'),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.check_circle_outline,
                  label: 'Sets',
                  value: '${weekSessions.fold(0, (s, x) => s + x.completedSets.length)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.scale_outlined,
                  label: 'Volume',
                  value: formatVolume(
                      weekSessions.fold(0.0, (s, x) => s + x.totalVolume)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.timer_outlined,
                  label: 'Time',
                  value:
                      '${weekSessions.fold(Duration.zero, (s, x) => s + x.duration).inMinutes}m',
                ),
              ),
            ],
          ),
          const SectionHeader('Quick actions'),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.timer,
                  label: 'Rest timer',
                  onTap: () =>
                      Navigator.of(context).push(RestTimerScreen.route()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.menu_book,
                  label: 'Exercises',
                  onTap: () => HomeShellScope.of(context)?.goTo(HomeTab.library),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.restaurant,
                  label: 'Nutrition',
                  onTap: () =>
                      HomeShellScope.of(context)?.goTo(HomeTab.nutrition),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    return Row(
      children: [
        const SetsLogo(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$greeting, $name',
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis),
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Profile',
          style: IconButton.styleFrom(backgroundColor: AppColors.card),
          onPressed: () => Navigator.of(context).push(ProfileScreen.route()),
          icon: const Icon(Icons.person_outline),
        ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.completedIds});
  final Set<String> completedIds;

  @override
  Widget build(BuildContext context) {
    final active = context.watch<ActiveWorkoutProvider>();
    final weekday = DateTime.now().weekday;
    final scheduled = Programme.forWeekday(weekday);

    // Pick what to show: in-progress > today's > first one still open this
    // week > next scheduled.
    WorkoutTemplate workout;
    String label;
    if (active.hasActive) {
      workout = active.template!;
      label = 'In progress';
    } else if (scheduled != null && !completedIds.contains(scheduled.id)) {
      workout = scheduled;
      label = "Today's workout";
    } else {
      final missed = Programme.workouts
          .where((w) => w.weekday < weekday && !completedIds.contains(w.id));
      if (missed.isNotEmpty) {
        workout = missed.first;
        label = 'Catch up · scheduled ${workout.dayName}';
      } else {
        workout = Programme.nextAfter(weekday);
        label = scheduled != null
            ? 'Done for today · next on ${workout.dayName}'
            : 'Rest day · next on ${workout.dayName}';
      }
    }
    final allDone = completedIds.length >= Programme.workouts.length &&
        !active.hasActive;

    return AppCard(
      highlight: true,
      padding: const EdgeInsets.all(20),
      onTap: () => Navigator.of(context)
          .push(WorkoutDetailScreen.route(workout)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone ? 'Week complete 🎉' : label,
                  style: const TextStyle(
                      color: AppColors.accent, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(workout.name,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 2),
                Text(workout.focus,
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  '${workout.exercises.length} exercises · '
                  '${workout.totalSets} sets · ~${workout.estimatedMinutes} min',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => startOrResumeWorkout(context, workout),
                  icon: Icon(active.hasActive
                      ? Icons.play_arrow
                      : Icons.bolt_rounded),
                  label: Text(active.hasActive ? 'Resume' : 'Start now'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accent.withValues(alpha: 0.06),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.25),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(Icons.fitness_center,
                size: 52, color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}

class _WeeklyLog extends StatelessWidget {
  const _WeeklyLog({
    required this.week,
    required this.completedIds,
    required this.streak,
  });

  final int week;
  final Set<String> completedIds;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final total = Programme.workouts.length;
    final count = completedIds.length;
    final today = DateTime.now().weekday;

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              ProgressRing(
                value: count / total,
                size: 76,
                stroke: 8,
                child: Text('$count/$total',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$count/$total completed',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Training week: Week $week'
                      '${week <= Programme.lengthWeeks ? ' of ${Programme.lengthWeeks}' : ''}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    if (streak > 0) ...[
                      const SizedBox(height: 6),
                      Pill('$streak-week streak',
                          icon: Icons.local_fire_department,
                          color: AppColors.warning),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          for (final w in Programme.workouts)
            _LogRow(
              workout: w,
              done: completedIds.contains(w.id),
              isToday: w.weekday == today,
              isPast: w.weekday < today,
            ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.workout,
    required this.done,
    required this.isToday,
    required this.isPast,
  });

  final WorkoutTemplate workout;
  final bool done;
  final bool isToday;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final status = done
        ? const Pill('Done', icon: Icons.check)
        : isToday
            ? const Pill('Today', color: AppColors.info)
            : isPast
                ? const Pill('Missed', color: AppColors.textMuted)
                : const Pill('Upcoming', color: AppColors.textMuted);
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(WorkoutDetailScreen.route(workout)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: done ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: '${workout.dayName}: ',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  TextSpan(
                    text: workout.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ]),
              ),
            ),
            status,
          ],
        ),
      ),
    );
  }
}

class _TrainingNotes extends StatefulWidget {
  const _TrainingNotes({
    required this.weekStart,
    required this.week,
    required this.completedIds,
  });

  final DateTime weekStart;
  final int week;
  final Set<String> completedIds;

  @override
  State<_TrainingNotes> createState() => _TrainingNotesState();
}

class _TrainingNotesState extends State<_TrainingNotes> {
  final _controller = TextEditingController();
  Timer? _debounce;
  DateTime? _loadedFor;
  late ProgressProvider _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _progress = context.read<ProgressProvider>();
    _load();
  }

  @override
  void didUpdateWidget(covariant _TrainingNotes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weekStart != widget.weekStart) _load();
  }

  Future<void> _load() async {
    if (_loadedFor == widget.weekStart) return;
    _loadedFor = widget.weekStart;
    final notes = await _progress.loadNotes(widget.weekStart);
    if (mounted) _controller.text = notes;
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600),
        () => _progress.saveNotes(widget.weekStart, value));
  }

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) {
      // Flush the pending edit.
      _debounce!.cancel();
      _progress.saveNotes(widget.weekStart, _controller.text);
    }
    _controller.dispose();
    super.dispose();
  }

  String _summary() {
    final b = StringBuffer()
      ..writeln('SETS · Weekly training log')
      ..writeln(
          '${widget.completedIds.length}/${Programme.workouts.length} completed')
      ..writeln('Training week: Week ${widget.week}')
      ..writeln();
    for (final w in Programme.workouts) {
      final mark = widget.completedIds.contains(w.id) ? '✅' : '⬜';
      b.writeln('$mark ${w.dayName}: ${w.name}');
    }
    final notes = _controller.text.trim();
    if (notes.isNotEmpty) {
      b
        ..writeln()
        ..writeln('Training notes:')
        ..writeln(notes);
    }
    return b.toString().trimRight();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.edit_note, color: AppColors.accent),
              SizedBox(width: 8),
              Text('Training notes',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            onChanged: _onChanged,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText:
                  'How did training feel this week? Energy, sleep, form cues…',
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _summary()));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Weekly progress copied')),
              );
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy weekly progress'),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: AppColors.accent),
          const SizedBox(height: 8),
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
