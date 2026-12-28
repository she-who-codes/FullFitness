import 'package:flutter/foundation.dart';

import '../safety/safety_profile.dart';
import '../wizard/wizard_answers.dart';

enum IssueTone {
  /// Must be fixed (or confirmed) before generating.
  fix,

  /// Good to know; the plan adapts.
  info,
}

/// One item on the Review page's "Before you start" list.
@immutable
class ReviewIssue {
  const ReviewIssue({
    required this.id,
    required this.message,
    this.tone = IssueTone.info,
    this.fixLabel,
    this.fix,
    this.editStep,
  });

  final String id;
  final String message;
  final IssueTone tone;

  /// A one-tap fix, when there is one.
  final String? fixLabel;
  final WizardAnswers Function(WizardAnswers answers)? fix;

  /// The step to open for anything the person should change themselves.
  final int? editStep;
}

const _muscleGoals = {MainGoal.buildMuscle, MainGoal.recomp, MainGoal.getStronger};

/// The design doc's conflict checks (Step 12), plus reminders the earlier
/// steps leave for the end. Checks the steps already prevent (picked days
/// not matching days per week) aren't repeated here.
List<ReviewIssue> reviewIssues(WizardAnswers a, DateTime today) {
  final safety = SafetyProfile.from(a, today);
  final issues = <ReviewIssue>[];
  final muscleGoal = _muscleGoals.contains(a.mainGoal);

  if (a.mainGoal == null) {
    issues.add(const ReviewIssue(
      id: 'no-goal',
      tone: IssueTone.fix,
      message: 'Pick a main goal so we know what kind of plan to build.',
      editStep: 3,
    ));
  }

  if (safety.needsParentConsent) {
    issues.add(const ReviewIssue(
      id: 'parent-consent',
      tone: IssueTone.fix,
      message: 'A parent or guardian needs to approve before your plan starts. '
          "We'll ask for their okay next.",
    ));
  }

  // Eating window vs workout time (Step 8 timing rule), if still open.
  final band = a.schedule.workoutTime;
  final exact = a.schedule.workoutClock;
  if (safety.allowFasting &&
      a.mealTiming.workoutOutsideWindow(band, exact: exact) == true) {
    final start = a.mealTiming.windowStartForWorkout(band, exact: exact)!;
    final h = start.hourOfPeriod == 0 ? 12 : start.hourOfPeriod;
    final m = start.minute.toString().padLeft(2, '0');
    final ampm = start.period.name.toUpperCase();
    issues.add(ReviewIssue(
      id: 'eating-window',
      tone: IssueTone.fix,
      message: 'You need to eat before workouts, but your workout time is outside your '
          'eating window.',
      fixLabel: 'Start eating at $h:$m $ampm',
      fix: (x) => x.copyWith(mealTiming: x.mealTiming.withStart(start)),
      editStep: 8,
    ));
  }

  if (a.workout.intensity != null &&
      safety.startingIntensity(a.workout.intensity) != a.workout.intensity) {
    issues.add(ReviewIssue(
      id: 'intensity',
      message: 'You picked ${a.workout.intensity!.label}, but you will start at '
          '${safety.startingIntensity(a.workout.intensity).label} until your doctor '
          'gives the okay. Step it up in Settings after that.',
    ));
  }

  if (muscleGoal && a.equipment.bodyweightOnly) {
    issues.add(const ReviewIssue(
      id: 'no-gear',
      message: 'No equipment is fine: your plan uses bodyweight progressions. Resistance '
          'bands or one adjustable dumbbell would add a lot if you ever want them.',
      editStep: 5,
    ));
  }

  if (muscleGoal && a.schedule.sessionLength == SessionLength.min15) {
    issues.add(const ReviewIssue(
      id: 'short-sessions',
      message: '15-minute sessions work for building muscle when there are more of them. '
          'Your plan packs each one with the moves that matter most.',
      editStep: 4,
    ));
  }

  final plantBased = a.food.dietStyle == DietStyle.vegan ||
      a.food.dietStyle == DietStyle.vegetarian;
  if (plantBased && muscleGoal && a.food.budget == Budget.tight) {
    issues.add(ReviewIssue(
      id: 'plant-protein-budget',
      message: 'Your protein will come mostly from lentils, beans and tofu'
          '${a.food.dietStyle == DietStyle.vegetarian ? ', plus eggs and dairy' : ''}: '
          'cheap, filling and easy to find.',
    ));
  }

  if (safety.gentleMode) {
    issues.add(const ReviewIssue(
      id: 'gentle',
      message: 'Gentle mode is on: no calorie or macro numbers, no fasting and flexible '
          'diet rules. You can change this in Settings.',
    ));
  }

  final check = a.workout.fitnessCheck;
  if (safety.holdFitnessCheck) {
    issues.add(const ReviewIssue(
      id: 'fitness-check-held',
      message: 'Your fitness check waits until your doctor gives the okay. Confirm it in '
          'Settings when you are ready.',
    ));
  } else if (!check.isComplete) {
    issues.add(const ReviewIssue(
      id: 'fitness-check-later',
      message: "We'll remind you to do your fitness check before your first progress test.",
      editStep: 6,
    ));
  }

  return issues;
}

/// Generating needs every "fix" item resolved, except parent consent,
/// which is collected right after (it isn't something the person fixes).
bool canGenerate(WizardAnswers a, DateTime today) => reviewIssues(a, today)
    .where((i) => i.tone == IssueTone.fix && i.id != 'parent-consent')
    .isEmpty;
