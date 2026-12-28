import '../safety/safety_profile.dart';
import '../wizard/wizard_answers.dart';

/// One summary card on the Review page.
class StepSummary {
  const StepSummary(this.step, this.title, this.lines);
  final int step;
  final String title;
  final String lines;
}

String _join(Iterable<String?> parts) =>
    parts.whereType<String>().where((p) => p.isNotEmpty).join(' · ');

/// One short line per step, from the answers so far. Unanswered parts are
/// left out rather than shown as "not set".
List<StepSummary> stepSummaries(WizardAnswers a, DateTime today) {
  final safety = SafetyProfile.from(a, today);
  final about = a.aboutYou;
  final imperial = about.units == Units.imperial;

  String? height() {
    final cm = about.heightCm;
    if (cm == null) return null;
    if (!imperial) return '${cm.round()} cm';
    final (ft, inches) = Convert.cmToFeetInches(cm);
    return '$ft′$inches″';
  }

  String? weight() {
    final kg = about.weightKg;
    if (kg == null) return null;
    return imperial ? '${Convert.kgToPounds(kg).round()} lb' : '${kg.round()} kg';
  }

  final health = <String>[
    if (safety.needsClearance) 'Doctor check-in first',
    if (safety.gentleMode) 'Gentle mode',
    if (safety.pregnancySafeOnly) 'Pregnancy-safe plan',
    if (a.health.painAreas.isNotEmpty) 'Working around ${a.health.painAreas.length} area(s)',
  ];

  final schedule = a.schedule;
  final timing = a.mealTiming;
  final fasting = !safety.allowFasting || !timing.wantsFasting
      ? 'No fasting'
      : (timing.schedule == null ? 'Fasting' : 'Fasting ${timing.schedule!.label}');

  final check = a.workout.fitnessCheck;
  final checkStatus = safety.holdFitnessCheck
      ? 'Fitness check on hold'
      : (check.isComplete ? 'Fitness check done' : 'Fitness check later');

  final style = a.coaching.effectiveStyle(gentleMode: safety.gentleMode);

  return [
    StepSummary(1, 'About you', _join([
      if (about.name.isNotEmpty) about.name,
      if (safety.age != null) '${safety.age}',
      height(),
      weight(),
      about.activity?.label,
    ])),
    StepSummary(2, 'Health & safety', health.isEmpty ? 'No changes needed' : health.join(' · ')),
    StepSummary(3, 'Goals', a.mainGoal?.label ?? 'Pick a main goal'),
    StepSummary(4, 'Plan & schedule', _join([
      a.planLength.label,
      '${schedule.daysPerWeek} days a week',
      schedule.sessionLength?.label,
    ])),
    StepSummary(5, 'Equipment', a.equipment.bodyweightOnly
        ? 'Bodyweight only'
        : (a.equipment.preset?.label ?? '${a.equipment.gear.length} items')),
    StepSummary(6, 'Workouts', _join([
      a.workout.experience?.label,
      'Starts ${safety.startingIntensity(a.workout.intensity).label}',
      checkStatus,
    ])),
    StepSummary(7, 'Food', _join([
      a.food.dietStyle?.label,
      a.comfortLevel.label,
      if (a.food.allergies.isNotEmpty) '${a.food.allergies.length} allergies',
      if (a.food.wantsShakes) 'Shakes',
    ])),
    StepSummary(8, 'Fasting & meal times', _join([
      if (timing.mealsPerDay != null) '${timing.mealsPerDay} meals',
      fasting,
    ])),
    StepSummary(9, 'Diet rules', a.dietRules.effectiveApproach(gentleMode: safety.gentleMode).label),
    StepSummary(10, 'Rewards', a.rewards.finishReward.isNotEmpty
        ? 'Finish: ${a.rewards.finishReward}'
        : (a.rewards.weeklyReward.isNotEmpty ? 'Weekly: ${a.rewards.weeklyReward}' : 'Name your rewards')),
    StepSummary(11, 'Motivation & check-ins', _join([
      style?.label,
      a.coaching.checkInWhen?.label.split(' (').first,
    ])),
  ];
}
