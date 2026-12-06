import '../models/user_profile.dart';

class ProteinFood {
  const ProteinFood(this.name, this.serving, this.proteinG);
  final String name;
  final String serving;
  final int proteinG;
}

class MealIdea {
  const MealIdea(this.name, this.description, this.proteinG);
  final String name;
  final String description;
  final int proteinG;
}

class MealSlot {
  const MealSlot(this.title, this.ideas);
  final String title;
  final List<MealIdea> ideas;
}

/// General, beginner-level nutrition guidance. Not medical advice.
class NutritionGuide {
  NutritionGuide._();

  /// Grams of protein per kg body weight — evidence-based range for people
  /// doing resistance training.
  static const proteinLowPerKg = 1.6;
  static const proteinHighPerKg = 2.2;

  static const fallbackProteinG = 120;

  static ({int low, int high})? proteinRange(double? weightKg) {
    if (weightKg == null || weightKg <= 0) return null;
    return (
      low: (weightKg * proteinLowPerKg).round(),
      high: (weightKg * proteinHighPerKg).round(),
    );
  }

  /// ~35 ml per kg body weight, plus extra on training days.
  static double? waterLitres(double? weightKg) {
    if (weightKg == null || weightKg <= 0) return null;
    return weightKg * 0.035;
  }

  /// Mifflin–St Jeor BMR × light-to-moderate activity factor (3 sessions/wk).
  static int? maintenanceCalories(UserProfile p) {
    if (p.weightKg == null || p.heightCm == null || p.age == null) return null;
    final base = 10 * p.weightKg! + 6.25 * p.heightCm! - 5 * p.age!;
    final bmr = switch (p.sex) {
      Sex.male => base + 5,
      Sex.female => base - 161,
      Sex.unspecified => base - 78,
    };
    return (bmr * 1.465).round();
  }

  static String calorieAdvice(TrainingGoal goal) => switch (goal) {
        TrainingGoal.buildMuscle =>
          'Eat roughly 200–300 kcal above maintenance for slow, lean gains.',
        TrainingGoal.getStronger =>
          'Eat around maintenance or slightly above to fuel strength gains.',
        TrainingGoal.loseFat =>
          'Eat roughly 300–500 kcal below maintenance and keep protein high to hold onto muscle.',
        TrainingGoal.generalFitness =>
          'Eating around maintenance is a great starting point.',
      };

  static const principles = [
    'Build every meal around a protein source.',
    'Fill half your plate with vegetables or salad.',
    'Choose mostly whole foods: potatoes, rice, oats, fruit, beans.',
    'Spread protein across 3–4 meals instead of one big serving.',
    'Eat a meal with carbs and protein 1–3 hours before training.',
    'Supplements are optional — food first. Whey or creatine are the only ones worth considering early on.',
  ];

  static const meals = [
    MealSlot('Breakfast', [
      MealIdea('Greek yoghurt bowl', '250 g Greek yoghurt, oats, berries, honey', 30),
      MealIdea('Egg & toast', '3 eggs scrambled, 2 slices wholegrain toast, tomato', 25),
      MealIdea('Protein oats', '60 g oats cooked in milk + 1 scoop whey, banana', 35),
    ]),
    MealSlot('Lunch', [
      MealIdea('Chicken rice bowl', '150 g chicken breast, rice, mixed veg, salsa', 45),
      MealIdea('Tuna wrap', '1 tin tuna, wholegrain wrap, salad, light mayo', 35),
      MealIdea('Bean & lentil chilli', 'Lentils, kidney beans, tomato, rice (vegetarian)', 25),
    ]),
    MealSlot('Dinner', [
      MealIdea('Salmon & potatoes', '150 g salmon fillet, baby potatoes, greens', 35),
      MealIdea('Beef stir-fry', '150 g lean beef strips, noodles, peppers, broccoli', 40),
      MealIdea('Tofu curry', '200 g firm tofu, chickpeas, spinach, rice', 30),
    ]),
    MealSlot('Snacks', [
      MealIdea('Cottage cheese & fruit', '200 g cottage cheese with pineapple', 24),
      MealIdea('Protein shake', '1 scoop whey in milk', 30),
      MealIdea('Boiled eggs', '2 eggs with a piece of fruit', 12),
    ]),
  ];

  static const proteinFoods = [
    ProteinFood('Chicken breast', '100 g cooked', 31),
    ProteinFood('Lean beef mince', '100 g cooked', 26),
    ProteinFood('Salmon', '100 g cooked', 25),
    ProteinFood('Tinned tuna', '1 tin (drained)', 25),
    ProteinFood('Greek yoghurt', '200 g', 20),
    ProteinFood('Cottage cheese', '200 g', 24),
    ProteinFood('Eggs', '2 large', 12),
    ProteinFood('Milk', '300 ml', 10),
    ProteinFood('Firm tofu', '150 g', 18),
    ProteinFood('Lentils', '200 g cooked', 18),
    ProteinFood('Chickpeas', '200 g cooked', 15),
    ProteinFood('Whey protein', '1 scoop (30 g)', 24),
  ];
}
