import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/programme.dart';
import '../data/training_repository.dart';
import '../providers/active_workout_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/rest_timer_provider.dart';
import '../widgets/common.dart';
import '../widgets/profile_form.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const ProfileScreen());

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProfileProvider>();
    final p = pp.profile;
    if (p == null) return const Scaffold();
    final progress = context.watch<ProgressProvider>();
    final bmi = p.bmi;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).push(_EditProfileScreen.route()),
            icon: const Icon(Icons.edit, size: 18),
            label: const Text('Edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.accentSoft,
                child: Text(
                  p.name.isEmpty ? '?' : p.name[0].toUpperCase(),
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.accent),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      '${p.experience.label} · ${p.goal.label}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.height,
                  label: 'Height',
                  value: p.heightCm == null
                      ? '–'
                      : '${p.heightCm!.toStringAsFixed(0)} cm',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Weight',
                  value: formatKg(p.weightKg),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.speed,
                  label: 'BMI',
                  value: bmi == null ? '–' : bmi.toStringAsFixed(1),
                ),
              ),
            ],
          ),
          if (bmi != null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'BMI is a rough guide only — it does not account for muscle mass.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
          const SectionHeader('Training details'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _InfoRow('Programme', Programme.name),
                _InfoRow('Training days', 'Mon · Wed · Fri'),
                _InfoRow(
                  'Started',
                  DateFormat('d MMM yyyy').format(p.programmeStart),
                ),
                _InfoRow('Current week',
                    'Week ${pp.currentWeek} of ${Programme.lengthWeeks}'),
                _InfoRow('Workouts completed', '${progress.totalWorkouts}'),
                if (p.age != null) _InfoRow('Age', '${p.age}'),
                _InfoRow('Sex', p.sex.label),
              ],
            ),
          ),
          const SectionHeader('Settings'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: const Text('Default rest time'),
                  subtitle: const Text('Used by the standalone rest timer'),
                  trailing: DropdownButton<int>(
                    value: p.defaultRestSeconds,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final s in const [30, 45, 60, 90, 120, 180])
                        DropdownMenuItem(
                            value: s, child: Text(formatClock(s))),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        pp.save(p.copyWith(defaultRestSeconds: v));
                      }
                    },
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Rest timer notifications'),
                  subtitle:
                      const Text('Alert when rest ends while app is closed'),
                  value: p.notificationsEnabled,
                  onChanged: (v) {
                    pp.save(p.copyWith(notificationsEnabled: v));
                    context.read<RestTimerProvider>().notificationsEnabled = v;
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('Restart programme'),
                  subtitle: const Text('Start again from Week 1 this week'),
                  onTap: () => _confirmRestart(context),
                ),
              ],
            ),
          ),
          const SectionHeader('Data'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.cloud_off_outlined),
                  title: Text('Stored on this device'),
                  subtitle: Text(
                      'All workouts work offline. Cloud backup is coming in a future version.'),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.delete_forever, color: AppColors.danger),
                  title: const Text('Reset all data',
                      style: TextStyle(color: AppColors.danger)),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(child: SetsLogo(size: 56)),
          const SizedBox(height: 6),
          const Center(
            child: Text('SETS v1.0',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRestart(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restart programme?'),
        content: const Text(
            'The week counter resets to Week 1. Your workout history is kept.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restart')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ProfileProvider>().restartProgramme();
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text(
            'This permanently deletes your profile, workouts and notes from '
            'this device. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final repo = context.read<TrainingRepository>();
    final profile = context.read<ProfileProvider>();
    final progress = context.read<ProgressProvider>();
    final active = context.read<ActiveWorkoutProvider>();
    context.read<RestTimerProvider>().skip();
    Navigator.of(context).popUntil((r) => r.isFirst);
    await repo.resetAll();
    active.clear();
    progress.clear();
    profile.clear();
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.textSecondary)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EditProfileScreen extends StatelessWidget {
  const _EditProfileScreen();

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const _EditProfileScreen());

  @override
  Widget build(BuildContext context) {
    final pp = context.read<ProfileProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          ProfileForm(
            initial: pp.profile,
            submitLabel: 'Save',
            onSubmit: (p) async {
              await pp.save(p);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
