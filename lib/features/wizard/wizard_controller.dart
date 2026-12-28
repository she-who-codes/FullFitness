import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'wizard_answers.dart';
import 'wizard_steps.dart';

/// Today's date. Overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

@immutable
class WizardState {
  const WizardState({
    this.pageIndex = 0,
    this.answers = const WizardAnswers(),
    this.returningToReview = false,
  });

  final int pageIndex;
  final WizardAnswers answers;

  /// Set when the person tapped Edit on the Review page; Continue then
  /// takes them straight back to Review.
  final bool returningToReview;

  WizardPageDef get page => wizardPages[pageIndex];
  bool get isFirst => pageIndex == 0;
  bool get isLast => pageIndex == wizardPages.length - 1;
  double get progress => (pageIndex + 1) / wizardPages.length;

  bool canContinue(DateTime today) =>
      page.canContinue?.call(answers, today) ?? true;

  WizardState copyWith({int? pageIndex, WizardAnswers? answers, bool? returningToReview}) =>
      WizardState(
        pageIndex: pageIndex ?? this.pageIndex,
        answers: answers ?? this.answers,
        returningToReview: returningToReview ?? this.returningToReview,
      );
}

class WizardController extends Notifier<WizardState> {
  @override
  WizardState build() => const WizardState();

  void start(SetupPath path) {
    state = WizardState(answers: state.answers.copyWith(path: path));
  }

  void next() {
    if (!state.isLast) state = state.copyWith(pageIndex: state.pageIndex + 1);
  }

  void back() {
    if (!state.isFirst) state = state.copyWith(pageIndex: state.pageIndex - 1);
  }

  /// From Review: open the first page of [step], then come back.
  void editStep(int step) {
    final index = wizardPages.indexWhere((p) => p.step == step);
    if (index >= 0) state = state.copyWith(pageIndex: index, returningToReview: true);
  }

  void backToReview() {
    state = state.copyWith(pageIndex: wizardPages.length - 1, returningToReview: false);
  }

  void update(WizardAnswers Function(WizardAnswers current) change) {
    state = state.copyWith(answers: change(state.answers));
  }

  void updateAboutYou(AboutYou Function(AboutYou current) change) =>
      update((a) => a.copyWith(aboutYou: change(a.aboutYou)));

  void updateHealth(HealthSafety Function(HealthSafety current) change) =>
      update((a) => a.copyWith(health: change(a.health)));

  void updateSchedule(PlanSchedule Function(PlanSchedule current) change) =>
      update((a) => a.copyWith(schedule: change(a.schedule)));

  void updateEquipment(EquipmentSetup Function(EquipmentSetup current) change) =>
      update((a) => a.copyWith(equipment: change(a.equipment)));

  void updateWorkout(WorkoutPrefs Function(WorkoutPrefs current) change) =>
      update((a) => a.copyWith(workout: change(a.workout)));

  void updateFood(FoodPrefs Function(FoodPrefs current) change) =>
      update((a) => a.copyWith(food: change(a.food)));

  void updateMealTiming(MealTiming Function(MealTiming current) change) =>
      update((a) => a.copyWith(mealTiming: change(a.mealTiming)));

  void updateDietRules(DietRules Function(DietRules current) change) =>
      update((a) => a.copyWith(dietRules: change(a.dietRules)));

  void updateRewards(RewardPrefs Function(RewardPrefs current) change) =>
      update((a) => a.copyWith(rewards: change(a.rewards)));

  void updateCoaching(CoachingPrefs Function(CoachingPrefs current) change) =>
      update((a) => a.copyWith(coaching: change(a.coaching)));

  void updateFitnessCheck(FitnessCheck Function(FitnessCheck current) change) =>
      updateWorkout((w) => w.copyWith(fitnessCheck: change(w.fitnessCheck)));
}

final wizardProvider =
    NotifierProvider<WizardController, WizardState>(WizardController.new);
