import 'package:flutter/widgets.dart';

import '../safety/safety_profile.dart';
import 'steps/about_you_basics_page.dart';
import 'steps/about_you_body_page.dart';
import 'steps/about_you_days_page.dart';
import 'steps/check_ins_page.dart';
import 'steps/coach_page.dart';
import 'steps/day_shape_page.dart';
import 'steps/diet_rules_page.dart';
import 'steps/drinks_shakes_page.dart';
import 'steps/equipment_list_page.dart';
import 'steps/experience_page.dart';
import 'steps/fasting_page.dart';
import 'steps/fitness_check_page.dart';
import 'steps/food_diet_page.dart';
import 'steps/food_life_page.dart';
import 'steps/food_tastes_page.dart';
import 'steps/goals_step.dart';
import 'steps/health_body_page.dart';
import 'steps/health_more_page.dart';
import 'steps/health_screening_page.dart';
import 'steps/kitchen_comfort_step.dart';
import 'steps/kitchen_limits_page.dart';
import 'steps/placeholder_step.dart';
import 'steps/plan_length_page.dart';
import 'steps/reminders_page.dart';
import 'steps/reward_setup_page.dart';
import 'steps/training_setup_page.dart';
import 'steps/training_style_page.dart';
import 'steps/weekly_schedule_page.dart';
import 'steps/your_rewards_page.dart';
import 'wizard_answers.dart';

typedef ContinueRule = bool Function(WizardAnswers answers, DateTime today);

/// One screen of the wizard. A step can span several pages, so no screen
/// holds more than a handful of questions.
class WizardPageDef {
  const WizardPageDef({
    required this.step,
    required this.builder,
    this.canContinue,
  });

  /// Design doc step number, 1–12.
  final int step;
  final WidgetBuilder builder;

  /// When set, Continue stays disabled until this returns true.
  final ContinueRule? canContinue;
}

const totalSteps = 12;

WizardPageDef _placeholder(int step, String section) => WizardPageDef(
      step: step,
      builder: (_) => PlaceholderStep(section: section, docStep: step),
    );

/// Every page, in order (design doc, Overview).
final wizardPages = <WizardPageDef>[
  WizardPageDef(
    step: 1,
    builder: (_) => const AboutYouBasicsPage(),
    canContinue: (answers, today) {
      final age = answers.aboutYou.ageOn(today);
      return age != null && age >= SafetyProfile.minimumAge;
    },
  ),
  WizardPageDef(
    step: 1,
    builder: (_) => const AboutYouBodyPage(),
    canContinue: (answers, _) =>
        answers.aboutYou.heightCm != null && answers.aboutYou.weightKg != null,
  ),
  WizardPageDef(step: 1, builder: (_) => const AboutYouDaysPage()),
  WizardPageDef(
    step: 2,
    builder: (_) => const HealthScreeningPage(),
    canContinue: (answers, _) => answers.health.acknowledgedDisclaimer,
  ),
  WizardPageDef(step: 2, builder: (_) => const HealthBodyPage()),
  WizardPageDef(step: 2, builder: (_) => const HealthMorePage()),
  WizardPageDef(step: 3, builder: (_) => const GoalsStep()),
  WizardPageDef(step: 4, builder: (_) => const PlanLengthPage()),
  WizardPageDef(
    step: 4,
    builder: (_) => const WeeklySchedulePage(),
    canContinue: (answers, _) => answers.schedule.daysMatchCount,
  ),
  WizardPageDef(step: 5, builder: (_) => const TrainingSetupPage()),
  WizardPageDef(step: 5, builder: (_) => const EquipmentListPage()),
  WizardPageDef(step: 6, builder: (_) => const ExperiencePage()),
  WizardPageDef(
    step: 6,
    builder: (_) => const FitnessCheckPage(),
    canContinue: (answers, today) =>
        answers.workout.fitnessCheck.canFinishSetup ||
        SafetyProfile.from(answers, today).holdFitnessCheck,
  ),
  WizardPageDef(step: 6, builder: (_) => const TrainingStylePage()),
  WizardPageDef(step: 7, builder: (_) => const FoodDietPage()),
  WizardPageDef(step: 7, builder: (_) => const FoodTastesPage()),
  WizardPageDef(step: 7, builder: (_) => const KitchenComfortStep()),
  WizardPageDef(step: 7, builder: (_) => const KitchenLimitsPage()),
  WizardPageDef(step: 7, builder: (_) => const FoodLifePage()),
  WizardPageDef(step: 7, builder: (_) => const DrinksShakesPage()),
  WizardPageDef(step: 8, builder: (_) => const DayShapePage()),
  WizardPageDef(step: 8, builder: (_) => const FastingPage()),
  WizardPageDef(step: 9, builder: (_) => const DietRulesPage()),
  WizardPageDef(step: 10, builder: (_) => const RewardSetupPage()),
  WizardPageDef(step: 10, builder: (_) => const YourRewardsPage()),
  WizardPageDef(step: 11, builder: (_) => const CoachPage()),
  WizardPageDef(step: 11, builder: (_) => const CheckInsPage()),
  WizardPageDef(step: 11, builder: (_) => const RemindersPage()),
  _placeholder(12, 'Review'),
];
