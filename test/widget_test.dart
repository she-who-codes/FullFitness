// Named widget_test.dart so `flutter create .` keeps it instead of adding
// the default counter test.
import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/meals/comfort_level.dart';
import 'package:fullfitness/features/meals/meal.dart';

Iterable<ComfortExample> picked(List<String> ids) =>
    comfortExamples.where((e) => ids.contains(e.id));

Meal meal({required String id, int? level, int steps = 2, int minutes = 5, String contains = ''}) {
  return Meal(
    id: id,
    name: id,
    levelRank: level,
    type: MealType.lunch,
    steps: steps,
    minutes: minutes,
    ingredientCount: 3,
    calories: 400,
    protein: 25,
    carbs: 40,
    fat: 10,
    tools: 'None',
    ingredients: const [],
    instructions: const [],
    diet: const [],
    contains: contains,
  );
}

void main() {
  group('ComfortLevel.fromPicked', () {
    test('nothing picked defaults to Grab & go', () {
      expect(ComfortLevel.fromPicked(const []), ComfortLevel.grabAndGo);
    });

    test('potato, wrap and eggs is Keep it simple', () {
      expect(
        ComfortLevel.fromPicked(picked(['potato', 'wrap', 'eggs'])),
        ComfortLevel.keepItSimple,
      );
    });

    test('mashed potatoes from scratch is Confident', () {
      expect(
        ComfortLevel.fromPicked(picked(['eggs', 'mashed'])),
        ComfortLevel.confident,
      );
    });
  });

  group('mealsFor', () {
    final all = [
      meal(id: 'easy', level: 1),
      meal(id: 'simple', level: 2, steps: 3, minutes: 10),
      meal(id: 'hard', level: 4, steps: 6, minutes: 35),
      meal(id: 'shake', steps: 1, minutes: 2, contains: 'Dairy (whey), peanuts'),
    ];

    test('includes lower levels and shakes, excludes higher levels', () {
      final ids = mealsFor(all, level: ComfortLevel.keepItSimple).map((m) => m.id);
      expect(ids, ['easy', 'simple', 'shake']);
    });

    test('drops meals that contain an allergen', () {
      final ids = mealsFor(all, level: ComfortLevel.confident, allergens: {'peanuts'})
          .map((m) => m.id);
      expect(ids, isNot(contains('shake')));
    });
  });
}
