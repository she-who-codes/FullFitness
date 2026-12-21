import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('off-plan meals per week', () {
    test('match the design doc at 3 meals a day', () {
      expect(DietApproach.strict.offPlanMealsPerWeek(3), 0);
      expect(DietApproach.ninetyTen.offPlanMealsPerWeek(3), 2);
      expect(DietApproach.eightyTwenty.offPlanMealsPerWeek(3), 4);
      expect(DietApproach.seventyThirty.offPlanMealsPerWeek(3), 6);
      expect(DietApproach.freeMeal.offPlanMealsPerWeek(3), 1);
      expect(DietApproach.freeDay.offPlanMealsPerWeek(3), 3);
      expect(DietApproach.guidelines.offPlanMealsPerWeek(3), isNull);
    });

    test('scale with meals per day', () {
      expect(DietApproach.eightyTwenty.offPlanMealsPerWeek(2), 3);
      expect(DietApproach.eightyTwenty.offPlanMealsPerWeek(5), 7);
      expect(DietApproach.freeDay.offPlanMealsPerWeek(4), 4);
    });

    test('unknown meals per day assumes 3', () {
      expect(DietApproach.eightyTwenty.offPlanMealsPerWeek(null), 4);
    });
  });

  group('Gentle mode', () {
    test('offers only 80/20, 70/30 and Guidelines only', () {
      final offered = DietApproach.values.where((a) => a.gentleOk).toSet();
      expect(offered, {
        DietApproach.eightyTwenty,
        DietApproach.seventyThirty,
        DietApproach.guidelines,
      });
    });

    test('a strict choice falls back to 80/20', () {
      const rules = DietRules(approach: DietApproach.strict);
      expect(rules.effectiveApproach(gentleMode: true), DietApproach.eightyTwenty);
      expect(rules.effectiveApproach(gentleMode: false), DietApproach.strict);
    });

    test('always picks up at the next meal', () {
      const rules = DietRules(offPlan: OffPlanResponse.rebalanceWeek);
      expect(rules.effectiveOffPlan(gentleMode: true), OffPlanResponse.nextMeal);
      expect(rules.effectiveOffPlan(gentleMode: false), OffPlanResponse.rebalanceWeek);
    });
  });

  test('defaults are 80/20 and next meal', () {
    const rules = DietRules();
    expect(rules.effectiveApproach(gentleMode: false), DietApproach.eightyTwenty);
    expect(rules.effectiveOffPlan(gentleMode: false), OffPlanResponse.nextMeal);
  });

  test('strict and guidelines have no free-meal days to pick', () {
    expect(DietApproach.strict.hasFreeMeals, isFalse);
    expect(DietApproach.guidelines.hasFreeMeals, isFalse);
    expect(DietApproach.freeDay.hasFreeMeals, isTrue);
  });
}
