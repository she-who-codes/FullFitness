import 'comfort_level.dart';

enum MealType { breakfast, lunch, dinner, snack, shake }

/// One meal from the Meal Library sheet (exported to assets/data/meals.json).
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.levelRank,
    required this.type,
    required this.steps,
    required this.minutes,
    required this.ingredientCount,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.tools,
    required this.ingredients,
    required this.instructions,
    required this.diet,
    required this.contains,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> strings(String key) =>
        (json[key] as List<dynamic>? ?? const []).cast<String>();
    return Meal(
      id: json['id'] as String,
      name: json['name'] as String,
      levelRank: json['level'] as int?,
      type: MealType.values.byName(json['type'] as String),
      steps: json['steps'] as int,
      minutes: json['minutes'] as int,
      ingredientCount: json['ingredientCount'] as int,
      calories: json['calories'] as int,
      protein: json['protein'] as int,
      carbs: json['carbs'] as int,
      fat: json['fat'] as int,
      tools: json['tools'] as String,
      ingredients: strings('ingredients'),
      instructions: strings('instructions'),
      diet: strings('diet'),
      contains: json['contains'] as String? ?? '',
    );
  }

  final String id;
  final String name;

  /// 1–4 for comfort levels; null for shakes, which fit any level.
  final int? levelRank;
  final MealType type;
  final int steps;
  final int minutes;
  final int ingredientCount;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String tools;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> diet;

  /// Allergen text, e.g. "Gluten, dairy".
  final String contains;
}

/// Meals a person can be given: at or below their level, within their
/// step and time caps, and free of their allergens.
List<Meal> mealsFor(
  List<Meal> all, {
  required ComfortLevel level,
  int? maxSteps,
  int? maxMinutes,
  Set<String> allergens = const {},
}) {
  return all.where((meal) {
    if (meal.levelRank != null && meal.levelRank! > level.rank) return false;
    if (maxSteps != null && meal.steps > maxSteps) return false;
    if (maxMinutes != null && meal.minutes > maxMinutes) return false;
    final contains = meal.contains.toLowerCase();
    return !allergens.any((a) => contains.contains(a.toLowerCase()));
  }).toList();
}
