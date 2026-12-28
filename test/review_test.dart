import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/review/review_checks.dart';
import 'package:fullfitness/features/review/review_summary.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';
import 'package:fullfitness/features/wizard/wizard_controller.dart';
import 'package:fullfitness/features/wizard/wizard_steps.dart';

final today = DateTime(2026, 12, 28);
final adult = AboutYou(birthDate: DateTime(1990, 1, 1));

Set<String> ids(WizardAnswers a) => reviewIssues(a, today).map((i) => i.id).toSet();

void main() {
  test('a complete, simple setup can generate', () {
    final a = WizardAnswers(aboutYou: adult, mainGoal: MainGoal.health);
    expect(canGenerate(a, today), isTrue);
    expect(reviewIssues(a, today).where((i) => i.tone == IssueTone.fix), isEmpty);
  });

  test('no main goal blocks generating', () {
    final a = WizardAnswers(aboutYou: adult);
    expect(ids(a), contains('no-goal'));
    expect(canGenerate(a, today), isFalse);
  });

  test('parent consent is flagged but does not block', () {
    final a = WizardAnswers(
      aboutYou: AboutYou(birthDate: DateTime(2012, 6, 1)),
      mainGoal: MainGoal.health,
    );
    expect(ids(a), contains('parent-consent'));
    expect(canGenerate(a, today), isTrue);
  });

  group('eating window conflict', () {
    WizardAnswers withWindow() => WizardAnswers(
          aboutYou: adult,
          mainGoal: MainGoal.loseFat,
          schedule: const PlanSchedule(workoutTime: WorkoutTime.earlyMorning),
          mealTiming: const MealTiming(
            fasting: FastingInterest.wantToTry,
            preWorkout: PreWorkoutFood.yes,
          )
              .withStart(const TimeOfDay(hour: 12, minute: 0))
              .withSchedule(FastingSchedule.sixteenEight),
        );

    test('is a fix item that blocks generating', () {
      final a = withWindow();
      expect(ids(a), contains('eating-window'));
      expect(canGenerate(a, today), isFalse);
    });

    test('its one-tap fix clears it', () {
      final a = withWindow();
      final issue = reviewIssues(a, today).firstWhere((i) => i.id == 'eating-window');
      final fixed = issue.fix!(a);
      expect(ids(fixed), isNot(contains('eating-window')));
      expect(canGenerate(fixed, today), isTrue);
    });
  });

  test('strength goal with no equipment is good-to-know', () {
    final a = WizardAnswers(aboutYou: adult, mainGoal: MainGoal.getStronger);
    final issue = reviewIssues(a, today).firstWhere((i) => i.id == 'no-gear');
    expect(issue.tone, IssueTone.info);
  });

  test('vegan, muscle goal and tight budget gets the plant-protein note', () {
    final a = WizardAnswers(
      aboutYou: adult,
      mainGoal: MainGoal.buildMuscle,
      food: const FoodPrefs(dietStyle: DietStyle.vegan, budget: Budget.tight),
    );
    expect(ids(a), contains('plant-protein-budget'));
  });

  test('Gentle mode is confirmed', () {
    final a = WizardAnswers(
      aboutYou: adult,
      mainGoal: MainGoal.health,
      health: const HealthSafety(eatingHistory: YesNoPrefer.preferNot),
    );
    expect(ids(a), contains('gentle'));
  });

  test('a capped intensity is explained', () {
    final a = WizardAnswers(
      aboutYou: adult,
      mainGoal: MainGoal.health,
      health: const HealthSafety(doctorLimits: YesNoUnsure.yes),
      workout: const WorkoutPrefs(intensity: Intensity.pushHard),
    );
    expect(ids(a), contains('intensity'));
    expect(ids(a), contains('fitness-check-held'));
  });

  test('summaries cover steps 1 to 11', () {
    final s = stepSummaries(WizardAnswers(aboutYou: adult), today);
    expect(s.map((x) => x.step), List.generate(11, (i) => i + 1));
    expect(s.firstWhere((x) => x.step == 3).lines, 'Pick a main goal');
  });

  test('height shows in feet and inches', () {
    final a = WizardAnswers(
      aboutYou: AboutYou(birthDate: DateTime(1990, 1, 1), heightCm: Convert.feetInchesToCm(5, 9)),
    );
    expect(stepSummaries(a, today).first.lines, contains('5′9″'));
  });

  test('Edit opens the step and Continue returns to Review', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(wizardProvider.notifier);
    controller.editStep(5);
    var state = container.read(wizardProvider);
    expect(state.page.step, 5);
    expect(state.returningToReview, isTrue);
    controller.backToReview();
    state = container.read(wizardProvider);
    expect(state.isLast, isTrue);
    expect(state.returningToReview, isFalse);
    expect(wizardPages.last.step, 12);
  });
}
