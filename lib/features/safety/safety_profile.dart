import 'package:flutter/foundation.dart';

import '../wizard/wizard_answers.dart';

/// What the plan is allowed to include, worked out from Steps 1 and 2
/// (design doc, "Automatic rules from this step"). Every later step and the
/// plan generator read this instead of re-checking answers themselves.
@immutable
class SafetyProfile {
  const SafetyProfile({
    required this.age,
    required this.tooYoung,
    required this.needsParentConsent,
    required this.olderAdult,
    required this.needsClearance,
    required this.gentleMode,
    required this.allowCalorieDeficit,
    required this.allowFasting,
    required this.fastingCaution,
    required this.heartRateCaution,
    required this.pregnancySafeOnly,
    required this.avoidAreas,
    required this.mobilityNeeds,
  });

  factory SafetyProfile.from(WizardAnswers answers, DateTime today) {
    final health = answers.health;
    final age = answers.aboutYou.ageOn(today);
    final minor = age != null && age < adultAge;
    final pregnancy = health.pregnancy?.changesPlan ?? false;
    final gentle = health.eatingHistory == YesNoPrefer.yes ||
        health.eatingHistory == YesNoPrefer.preferNot;
    final medsFlag = health.medication == YesNoUnsure.yes ||
        health.medication == YesNoUnsure.notSure;

    return SafetyProfile(
      age: age,
      tooYoung: age != null && age < minimumAge,
      needsParentConsent: age != null && age >= minimumAge && age < adultAge,
      olderAdult: age != null && age >= olderAdultAge,
      needsClearance: health.doctorLimits == YesNoUnsure.yes ||
          health.doctorLimits == YesNoUnsure.notSure ||
          health.conditions.isNotEmpty ||
          pregnancy,
      gentleMode: gentle,
      allowCalorieDeficit: !minor && !pregnancy,
      allowFasting: !minor && !pregnancy && !gentle,
      fastingCaution: health.conditions.contains(Condition.diabetes) || medsFlag,
      heartRateCaution: medsFlag,
      pregnancySafeOnly: pregnancy,
      avoidAreas: health.painAreas,
      mobilityNeeds: health.mobility,
    );
  }

  /// The intensity the plan starts at. A clearance flag starts everyone at
  /// Gentle until they confirm with their doctor; otherwise the person's
  /// choice, defaulting to Challenging.
  Intensity startingIntensity(Intensity? chosen) =>
      needsClearance ? Intensity.gentle : (chosen ?? Intensity.challenging);

  /// Fitness-check tests swap to safer versions (design doc 6.3).
  bool get saferFitnessTests =>
      needsClearance || pregnancySafeOnly || olderAdult ||
      mobilityNeeds.isNotEmpty || avoidAreas.isNotEmpty;

  /// A pending clearance holds the fitness check until the person confirms
  /// their doctor's okay.
  bool get holdFitnessCheck => needsClearance;

  static const minimumAge = 12;
  static const adultAge = 18;
  static const olderAdultAge = 65;

  final int? age;

  /// Under 12: sign-up is blocked.
  final bool tooYoung;

  /// 12–17: a parent or guardian must agree.
  final bool needsParentConsent;

  /// 65+: balance and mobility work added; impact work is opt-in.
  final bool olderAdult;

  /// Show "check with your doctor" and start at low intensity.
  final bool needsClearance;

  /// No calorie or macro numbers, weigh-ins off by default, no fasting,
  /// no "strict" diet rules.
  final bool gentleMode;

  final bool allowCalorieDeficit;
  final bool allowFasting;

  /// Show a "talk to your doctor first" note before any fasting option.
  final bool fastingCaution;

  /// Avoid heart-rate targets; use effort ("how hard it feels") instead.
  final bool heartRateCaution;

  final bool pregnancySafeOnly;

  /// Exercises that load these areas are swapped out.
  final Set<BodyArea> avoidAreas;

  /// Filters the exercise library to seated or supported variants.
  final Set<MobilityNeed> mobilityNeeds;
}
