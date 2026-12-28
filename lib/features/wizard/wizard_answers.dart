import 'package:flutter/foundation.dart';

import '../meals/comfort_level.dart';
import 'models/about_you.dart';
import 'models/coaching_prefs.dart';
import 'models/diet_rules.dart';
import 'models/equipment_setup.dart';
import 'models/food_prefs.dart';
import 'models/health_safety.dart';
import 'models/meal_timing.dart';
import 'models/plan_schedule.dart';
import 'models/reward_prefs.dart';
import 'models/workout_prefs.dart';

export 'models/about_you.dart';
export 'models/coaching_prefs.dart';
export 'models/diet_rules.dart';
export 'models/equipment_setup.dart';
export 'models/food_prefs.dart';
export 'models/health_safety.dart';
export 'models/meal_timing.dart';
export 'models/plan_schedule.dart';
export 'models/reward_prefs.dart';
export 'models/workout_prefs.dart';

enum SetupPath { full, quick }

enum MainGoal {
  loseFat('Lose fat'),
  buildMuscle('Build muscle'),
  recomp('Lose fat and build muscle'),
  getStronger('Get stronger'),
  endurance('Improve cardio and endurance'),
  mobility('Improve mobility and flexibility'),
  health('More energy and general health'),
  event('Train for an event');

  const MainGoal(this.label);
  final String label;
}

/// Everything the wizard has collected so far. Steps not built yet will add
/// their own fields here as they are implemented.
@immutable
class WizardAnswers {
  const WizardAnswers({
    this.path = SetupPath.full,
    this.aboutYou = const AboutYou(),
    this.health = const HealthSafety(),
    this.mainGoal,
    this.schedule = const PlanSchedule(),
    this.equipment = const EquipmentSetup(),
    this.workout = const WorkoutPrefs(),
    this.food = const FoodPrefs(),
    this.mealTiming = const MealTiming(),
    this.dietRules = const DietRules(),
    this.rewards = const RewardPrefs(),
    this.coaching = const CoachingPrefs(),
    this.comfortExampleIds = const {},
  });

  final SetupPath path;

  /// Step 1.
  final AboutYou aboutYou;

  /// Step 2.
  final HealthSafety health;

  /// Step 3.1.
  final MainGoal? mainGoal;

  /// Step 4.
  final PlanSchedule schedule;

  /// Step 5.
  final EquipmentSetup equipment;

  /// Step 6.
  final WorkoutPrefs workout;

  /// Step 7.
  final FoodPrefs food;

  /// Step 8.
  final MealTiming mealTiming;

  /// Step 9.
  final DietRules dietRules;

  /// Step 10.
  final RewardPrefs rewards;

  /// Step 11.
  final CoachingPrefs coaching;

  /// The chosen plan length, or the one recommended for the main goal.
  PlanLength get planLength =>
      schedule.length ?? PlanLength.recommendedFor(mainGoal);

  /// Step 7.7: ids of [comfortExamples] the person would happily make.
  final Set<String> comfortExampleIds;

  ComfortLevel get comfortLevel => ComfortLevel.fromPicked(
        comfortExamples.where((e) => comfortExampleIds.contains(e.id)),
      );

  WizardAnswers copyWith({
    SetupPath? path,
    AboutYou? aboutYou,
    HealthSafety? health,
    MainGoal? mainGoal,
    PlanSchedule? schedule,
    EquipmentSetup? equipment,
    WorkoutPrefs? workout,
    FoodPrefs? food,
    MealTiming? mealTiming,
    DietRules? dietRules,
    RewardPrefs? rewards,
    CoachingPrefs? coaching,
    Set<String>? comfortExampleIds,
  }) {
    return WizardAnswers(
      path: path ?? this.path,
      aboutYou: aboutYou ?? this.aboutYou,
      health: health ?? this.health,
      mainGoal: mainGoal ?? this.mainGoal,
      schedule: schedule ?? this.schedule,
      equipment: equipment ?? this.equipment,
      workout: workout ?? this.workout,
      food: food ?? this.food,
      mealTiming: mealTiming ?? this.mealTiming,
      dietRules: dietRules ?? this.dietRules,
      rewards: rewards ?? this.rewards,
      coaching: coaching ?? this.coaching,
      comfortExampleIds: comfortExampleIds ?? this.comfortExampleIds,
    );
  }
}
