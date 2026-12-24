import 'package:flutter/foundation.dart';

import 'plan_schedule.dart' show PlanLength;

const Object _unset = Object();

/// Design doc 10.1. Donating to a cause is planned for v2, so it isn't
/// offered yet.
enum RewardType {
  badges('Badges and levels'),
  streaks('Streaks'),
  unlocks('Unlocking new workouts or recipes'),
  progressCharts('Progress reports and charts'),
  ownTreats('Treats I choose myself'),
  sharing('Sharing wins with friends');

  const RewardType(this.label);
  final String label;
}

/// Design doc 10.3. [level] orders them for filtering suggestions.
enum RewardBudget {
  freeOnly('Free rewards only', 0),
  small('Small', 1),
  medium('Medium', 2),
  bigFinish('Big for the finish', 3);

  const RewardBudget(this.label, this.level);
  final String label;
  final int level;
}

enum RewardTier {
  weekly('Weekly', 'small'),
  phase('Each phase', 'medium'),
  finish('Plan complete', 'big');

  const RewardTier(this.label, this.size);
  final String label;
  final String size;
}

/// Design doc 10.4 — what counts toward rewards.
enum RewardSignal {
  workouts('Workouts done'),
  mealsOnPlan('Meals on plan'),
  checkIns('Daily check-ins'),
  sleep('Sleep goal'),
  steps('Step goal'),
  personalRecords('Personal records');

  const RewardSignal(this.label);
  final String label;

  /// Sleep and steps are off by default until watch sync arrives, since in
  /// v1 they only count when logged by hand.
  static const defaults = {workouts, mealsOnPlan, checkIns, personalRecords};

  /// Logged by hand in v1 (no watch sync yet).
  bool get manualInV1 => this == sleep || this == steps;
}

/// A suggestion chip for 10.2. [cost]: 0 free, 1 small, 2 medium, 3 big.
@immutable
class RewardIdea {
  const RewardIdea(this.label, this.tier, this.cost, {this.isFood = false});
  final String label;
  final RewardTier tier;
  final int cost;

  /// Food ideas are never suggested in Gentle mode.
  final bool isFood;
}

const rewardIdeas = <RewardIdea>[
  RewardIdea('New playlist', RewardTier.weekly, 0),
  RewardIdea('Movie night', RewardTier.weekly, 0),
  RewardIdea('Sleep in', RewardTier.weekly, 0),
  RewardIdea('An hour for a hobby', RewardTier.weekly, 0),
  RewardIdea('Favorite coffee', RewardTier.weekly, 1, isFood: true),
  RewardIdea('New book', RewardTier.weekly, 1),
  RewardIdea('Day at the park or lake', RewardTier.phase, 0),
  RewardIdea('New workout gear', RewardTier.phase, 2),
  RewardIdea('Massage', RewardTier.phase, 2),
  RewardIdea('Dinner out', RewardTier.phase, 2, isFood: true),
  RewardIdea('Day trip', RewardTier.finish, 1),
  RewardIdea('New shoes', RewardTier.finish, 2),
  RewardIdea('Spa day', RewardTier.finish, 3),
  RewardIdea('Weekend away', RewardTier.finish, 3),
  RewardIdea('Concert tickets', RewardTier.finish, 3),
];

/// Suggestions for a tier within the budget. "Big for the finish" keeps the
/// weekly and phase ideas small and saves the big ones for the end.
List<RewardIdea> ideasFor(RewardTier tier, RewardBudget? budget, {required bool gentleMode}) {
  final cap = switch (budget) {
    null => 3,
    RewardBudget.bigFinish => tier == RewardTier.finish ? 3 : 1,
    final b => b.level,
  };
  return rewardIdeas
      .where((i) => i.tier == tier && i.cost <= cap && !(gentleMode && i.isFood))
      .toList();
}

/// How rewards are earned (design doc 10, "Earning rules").
class RewardRules {
  RewardRules._();

  /// Weekly tier: all but one planned workout (plans run 2–7 days, so this
  /// is about 80% at 5 days and never needs a perfect week), plus 5+
  /// check-ins. A straight 80% would demand every workout at 4 days.
  static int workoutsNeeded(int planned) => planned <= 1 ? planned : planned - 1;

  static const checkInsNeeded = 5;

  static bool weeklyEarned({
    required int planned,
    required int done,
    required int checkIns,
  }) =>
      done >= workoutsNeeded(planned) && checkIns >= checkInsNeeded;

  /// Phase tier: 75%+ adherence for the phase, or a better progress test.
  static const phaseAdherence = 0.75;

  /// 3-week plans have one phase that ends on the plan's last day, so the
  /// phase tier is skipped and only weekly and plan complete remain.
  static bool hasPhaseTier(PlanLength length) => length.weeks >= 6;

  /// A missed stretch is 3 or more days in a row with no check-in or workout.
  static const missedStretchDays = 3;

  /// Comeback: back within 3 days of a missed stretch starting to count,
  /// i.e. after 3 to 6 days away.
  static bool isComeback(int daysAway) =>
      daysAway >= missedStretchDays && daysAway < missedStretchDays * 2 + 1;
}

/// Step 10 answers.
@immutable
class RewardPrefs {
  const RewardPrefs({
    this.types = const {},
    this.budget,
    this.signals,
    this.weeklyReward = '',
    this.phaseReward = '',
    this.finishReward = '',
  });

  final Set<RewardType> types;
  final RewardBudget? budget;

  /// Null until changed; [effectiveSignals] uses [RewardSignal.defaults].
  final Set<RewardSignal>? signals;
  final String weeklyReward;
  final String phaseReward;
  final String finishReward;

  /// Gentle mode never scores meals.
  Set<RewardSignal> effectiveSignals({required bool gentleMode}) {
    final chosen = signals ?? RewardSignal.defaults;
    return gentleMode ? ({...chosen}..remove(RewardSignal.mealsOnPlan)) : chosen;
  }

  String rewardFor(RewardTier tier) => switch (tier) {
        RewardTier.weekly => weeklyReward,
        RewardTier.phase => phaseReward,
        RewardTier.finish => finishReward,
      };

  RewardPrefs withReward(RewardTier tier, String value) => switch (tier) {
        RewardTier.weekly => copyWith(weeklyReward: value),
        RewardTier.phase => copyWith(phaseReward: value),
        RewardTier.finish => copyWith(finishReward: value),
      };

  RewardPrefs copyWith({
    Set<RewardType>? types,
    Object? budget = _unset,
    Object? signals = _unset,
    String? weeklyReward,
    String? phaseReward,
    String? finishReward,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return RewardPrefs(
      types: types ?? this.types,
      budget: pick(budget, this.budget),
      signals: pick(signals, this.signals),
      weeklyReward: weeklyReward ?? this.weeklyReward,
      phaseReward: phaseReward ?? this.phaseReward,
      finishReward: finishReward ?? this.finishReward,
    );
  }
}
