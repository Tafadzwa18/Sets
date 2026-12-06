import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/nutrition_guide.dart';
import '../providers/profile_provider.dart';
import '../widgets/common.dart';
import 'profile_screen.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final protein = NutritionGuide.proteinRange(profile?.weightKg);
    final water = NutritionGuide.waterLitres(profile?.weightKg);
    final kcal =
        profile == null ? null : NutritionGuide.maintenanceCalories(profile);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Nutrition guide',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          const Text('Simple habits that fuel your training',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          AppCard(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.egg_alt_outlined, color: AppColors.accent),
                    SizedBox(width: 8),
                    Text('Daily protein target',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  protein == null
                      ? '~${NutritionGuide.fallbackProteinG} g'
                      : '${protein.low}–${protein.high} g',
                  style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: AppColors.accent),
                ),
                const SizedBox(height: 4),
                Text(
                  protein == null
                      ? 'Add your weight in your profile for a personalised target.'
                      : 'Based on ${profile!.weightKg!.toStringAsFixed(0)} kg × '
                          '${NutritionGuide.proteinLowPerKg}–${NutritionGuide.proteinHighPerKg} g/kg. '
                          'That is about ${(protein.low / 4).round()} g per meal over 4 meals.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, height: 1.4),
                ),
                if (protein == null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).push(ProfileScreen.route()),
                    child: const Text('Update profile'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.water_drop_outlined,
                  label: 'Water',
                  value: water == null
                      ? '2–3 L'
                      : '${water.toStringAsFixed(1)} L',
                  iconColor: AppColors.info,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Maintenance',
                  value: kcal == null ? 'Add details' : '~$kcal kcal',
                  iconColor: AppColors.warning,
                ),
              ),
            ],
          ),
          if (profile != null) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.flag_outlined, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${profile.goal.label}: ${NutritionGuide.calorieAdvice(profile.goal)}',
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('Basic principles'),
          AppCard(
              child: NumberedList(NutritionGuide.principles, bullet: true)),
          const SectionHeader('Meal suggestions'),
          for (final slot in NutritionGuide.meals) ...[
            _MealSlotCard(slot: slot),
            const SizedBox(height: 10),
          ],
          const SectionHeader('Protein sources'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Column(
              children: [
                for (final f in NutritionGuide.proteinFoods)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(f.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        Text(f.serving,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 48,
                          child: Text('${f.proteinG} g',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accent)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'General guidance for healthy adults, not medical advice. '
            'If you have a medical condition, are pregnant, or have a history '
            'of disordered eating, speak to a doctor or registered dietitian.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MealSlotCard extends StatelessWidget {
  const _MealSlotCard({required this.slot});
  final MealSlot slot;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(slot.title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${slot.ideas.length} ideas',
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 12)),
          iconColor: AppColors.accent,
          collapsedIconColor: AppColors.textMuted,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final m in slot.ideas)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          Text(m.description,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                    Pill('${m.proteinG} g protein'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
