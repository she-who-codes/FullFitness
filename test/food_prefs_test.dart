import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/meals/comfort_level.dart';
import 'package:fullfitness/features/meals/meal.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

Meal meal(String id, {String contains = '', int steps = 2, int minutes = 5}) => Meal(
      id: id,
      name: id,
      levelRank: 1,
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

void main() {
  group('step and time limits follow the comfort level until changed', () {
    test('Keep it simple means 3 steps and 10 minutes', () {
      const food = FoodPrefs();
      expect(food.effectiveStepCap(ComfortLevel.keepItSimple), StepCap.upTo3);
      expect(food.effectiveTimeCap(ComfortLevel.keepItSimple), TimeCap.min10);
    });

    test('Confident means no limit', () {
      const food = FoodPrefs();
      expect(food.effectiveStepCap(ComfortLevel.confident).max, isNull);
      expect(food.effectiveTimeCap(ComfortLevel.confident).max, isNull);
    });

    test('a chosen limit wins', () {
      const food = FoodPrefs(stepCap: StepCap.upTo2, timeCap: TimeCap.min5);
      expect(food.effectiveStepCap(ComfortLevel.confident), StepCap.upTo2);
      expect(food.effectiveTimeCap(ComfortLevel.confident), TimeCap.min5);
    });
  });

  group('tracking', () {
    test('Gentle mode swaps number tracking for following the meals', () {
      const food = FoodPrefs(tracking: Tracking.caloriesMacros);
      expect(food.effectiveTracking(gentleMode: true), Tracking.followMeals);
      expect(food.effectiveTracking(gentleMode: false), Tracking.caloriesMacros);
    });

    test('Gentle mode keeps hand-size portions', () {
      const food = FoodPrefs(tracking: Tracking.handPortions);
      expect(food.effectiveTracking(gentleMode: true), Tracking.handPortions);
    });
  });

  group('allergies filter meals', () {
    final meals = [
      meal('shake', contains: 'Dairy (whey), peanuts'),
      meal('wrap', contains: 'Gluten, dairy'),
      meal('salmon', contains: 'Fish'),
      meal('chicken'),
    ];

    test('peanut allergy removes the peanut shake only', () {
      const food = FoodPrefs(allergies: {Allergen.peanuts});
      final ids = mealsFor(meals, level: ComfortLevel.confident, allergens: food.allergenTerms)
          .map((m) => m.id);
      expect(ids, ['wrap', 'salmon', 'chicken']);
    });

    test('dairy allergy removes both dairy meals', () {
      const food = FoodPrefs(allergies: {Allergen.dairy});
      final ids = mealsFor(meals, level: ComfortLevel.confident, allergens: food.allergenTerms)
          .map((m) => m.id);
      expect(ids, ['salmon', 'chicken']);
    });

    test('a typed allergy counts too', () {
      const food = FoodPrefs(allergyOther: 'Fish');
      expect(food.allergenTerms, contains('fish'));
    });
  });

  test('wantsShakes', () {
    expect(const FoodPrefs(shakes: ShakeFrequency.someDays).wantsShakes, isTrue);
    expect(const FoodPrefs(shakes: ShakeFrequency.none).wantsShakes, isFalse);
    expect(const FoodPrefs().wantsShakes, isFalse);
  });
}
