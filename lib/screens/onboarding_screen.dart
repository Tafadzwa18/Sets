import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/profile_provider.dart';
import '../widgets/common.dart';
import '../widgets/profile_form.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            const Center(child: SetsLogo(size: 150)),
            const SizedBox(height: 20),
            Text(
              'Welcome to SETS',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your beginner-friendly training companion. A simple 3-day '
              'programme, guided sets and reps, and progress you can see.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            const _ProgrammePreview(),
            const SizedBox(height: 24),
            Text('About you', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text(
              'Height, weight and age are optional — they personalise your '
              'nutrition guide. Everything stays on this device.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            ProfileForm(
              submitLabel: 'Start Week 1',
              onSubmit: (p) =>
                  context.read<ProfileProvider>().createFirstUser(p),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgrammePreview extends StatelessWidget {
  const _ProgrammePreview();

  @override
  Widget build(BuildContext context) {
    Widget day(String d, String w) => Expanded(
          child: Column(
            children: [
              Text(d,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 4),
              Text(w,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.accent)),
            ],
          ),
        );
    return AppCard(
      highlight: true,
      child: Column(
        children: [
          const Text('3 sessions · 8 weeks · full body',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(children: [
            day('Monday', 'Workout A'),
            day('Wednesday', 'Workout B'),
            day('Friday', 'Workout C'),
          ]),
        ],
      ),
    );
  }
}
