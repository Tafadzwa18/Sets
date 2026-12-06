import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/exercise_library.dart';
import '../models/exercise.dart';
import '../widgets/common.dart';
import 'exercise_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  MuscleGroup? _group;

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final items = ExerciseLibrary.all.where((e) {
      if (_group != null && e.group != _group) return false;
      if (q.isEmpty) return true;
      return e.name.toLowerCase().contains(q) ||
          e.primaryMuscles.any((m) => m.toLowerCase().contains(q)) ||
          e.equipment.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exercise library',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${ExerciseLibrary.all.length} beginner-friendly movements',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search exercise, muscle or equipment',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                _chip('All', _group == null, () => setState(() => _group = null)),
                for (final g in MuscleGroup.values)
                  _chip(g.label, _group == g,
                      () => setState(() => _group = _group == g ? null : g)),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text('No exercises match your search',
                        style: TextStyle(color: AppColors.textMuted)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ExerciseTile(items[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          side: BorderSide(
              color: selected ? AppColors.accent : AppColors.border),
          onSelected: (_) => onTap(),
        ),
      );
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile(this.exercise);
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () =>
          Navigator.of(context).push(ExerciseDetailScreen.route(exercise)),
      child: Row(
        children: [
          ExerciseBadge(exercise, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  exercise.primaryMuscles.join(' · '),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(exercise.equipment,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
