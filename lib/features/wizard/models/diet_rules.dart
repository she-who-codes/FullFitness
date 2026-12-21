import 'package:flutter/foundation.dart';

import 'plan_schedule.dart' show Weekday;

const Object _unset = Object();

/// Design doc 9.1. Off-plan meals are planned, so enjoying them counts as
/// following the plan.
enum DietApproach {
  strict('Strict', 'Every meal on plan', 0.0, gentleOk: false),
  ninetyTen('90/10', 'Mostly on plan', 0.1, gentleOk: false),
  eightyTwenty('80/20', 'On plan most of the time, with room for life', 0.2, gentleOk: true),
  seventyThirty('70/30', 'Relaxed, building habits first', 0.3, gentleOk: true),
  freeMeal('One free meal a week', 'One planned meal of anything', null, gentleOk: false),
  freeDay('One free day a week', 'One full day without a plan', null, gentleOk: false),
  guidelines('Guidelines only', 'No set meals; daily targets and habit tips', null, gentleOk: true);

  const DietApproach(this.label, this.detail, this.offPlanShare, {required this.gentleOk});
  final String label;
  final String detail;

  /// Share of the week's meals planned off-plan, for the percentage rules.
  final double? offPlanShare;

  /// Gentle mode offers only 80/20, 70/30 and Guidelines only.
  final bool gentleOk;

  static const recommended = eightyTwenty;

  /// Planned off-plan meals a week, given meals per day (Step 8.6; 3 if
  /// unknown). Null for Guidelines only, which has no set meals.
  int? offPlanMealsPerWeek(int? mealsPerDay) {
    final perDay = mealsPerDay ?? 3;
    return switch (this) {
      DietApproach.freeMeal => 1,
      DietApproach.freeDay => perDay,
      DietApproach.guidelines => null,
      _ => (perDay * 7 * offPlanShare!).round(),
    };
  }

  /// Whether the person picks days for off-plan meals (9.2).
  bool get hasFreeMeals {
    final count = offPlanMealsPerWeek(3);
    return count != null && count > 0;
  }
}

/// Design doc 9.4.
enum OffPlanResponse {
  nextMeal('Just pick up at the next meal'),
  lightenToday('Lighten the rest of today a little'),
  rebalanceWeek('Show me how to rebalance the week');

  const OffPlanResponse(this.label);
  final String label;

  static const recommended = nextMeal;
}

/// Design doc 9.3 — a date the plan flexes around.
@immutable
class Occasion {
  const Occasion(this.name, this.date);
  final String name;
  final DateTime date;
}

/// Step 9 answers.
@immutable
class DietRules {
  const DietRules({
    this.approach,
    this.freeDays = const {},
    this.spreadOut = false,
    this.planOccasions = false,
    this.occasions = const [],
    this.offPlan,
  });

  /// Null until picked; [effectiveApproach] uses the recommended 80/20.
  final DietApproach? approach;
  final Set<Weekday> freeDays;

  /// "Let the app spread them out" instead of picking days.
  final bool spreadOut;
  final bool planOccasions;
  final List<Occasion> occasions;
  final OffPlanResponse? offPlan;

  /// The approach the plan uses. In Gentle mode, a choice Gentle mode doesn't
  /// offer falls back to 80/20.
  DietApproach effectiveApproach({required bool gentleMode}) {
    final chosen = approach ?? DietApproach.recommended;
    return gentleMode && !chosen.gentleOk ? DietApproach.recommended : chosen;
  }

  /// Gentle mode never asks 9.4 and always picks up at the next meal, so
  /// nothing nudges toward making up for a meal.
  OffPlanResponse effectiveOffPlan({required bool gentleMode}) =>
      gentleMode ? OffPlanResponse.nextMeal : (offPlan ?? OffPlanResponse.recommended);

  DietRules copyWith({
    Object? approach = _unset,
    Set<Weekday>? freeDays,
    bool? spreadOut,
    bool? planOccasions,
    List<Occasion>? occasions,
    Object? offPlan = _unset,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return DietRules(
      approach: pick(approach, this.approach),
      freeDays: freeDays ?? this.freeDays,
      spreadOut: spreadOut ?? this.spreadOut,
      planOccasions: planOccasions ?? this.planOccasions,
      occasions: occasions ?? this.occasions,
      offPlan: pick(offPlan, this.offPlan),
    );
  }
}
