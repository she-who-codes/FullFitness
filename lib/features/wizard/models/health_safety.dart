import 'package:flutter/foundation.dart';

const Object _unset = Object();

enum YesNoUnsure {
  yes('Yes'),
  no('No'),
  notSure('Not sure');

  const YesNoUnsure(this.label);
  final String label;
}

enum YesNoPrefer {
  yes('Yes'),
  no('No'),
  preferNot('Prefer not to say');

  const YesNoPrefer(this.label);
  final String label;
}

/// Design doc 2.2.
enum Condition {
  heart('Heart condition'),
  bloodPressure('High blood pressure'),
  diabetes('Diabetes'),
  asthma('Asthma'),
  chestPain('Chest pain or dizziness when active'),
  recentSurgery('Surgery in the past 6 months');

  const Condition(this.label);
  final String label;
}

/// Design doc 2.3.
enum BodyArea {
  neck('Neck'),
  shoulders('Shoulders'),
  elbows('Elbows'),
  wrists('Wrists'),
  upperBack('Upper back'),
  lowerBack('Lower back'),
  hips('Hips'),
  knees('Knees'),
  anklesFeet('Ankles or feet');

  const BodyArea(this.label);
  final String label;
}

/// Design doc 2.4.
enum MobilityNeed {
  wheelchair('Wheelchair user'),
  lowerBody('Limited lower-body use'),
  upperBody('Limited upper-body use'),
  balance('Balance issues'),
  vision('Visual impairment'),
  hearing('Hearing impairment'),
  chronicPainFatigue('Chronic pain or fatigue');

  const MobilityNeed(this.label);
  final String label;
}

/// Design doc 2.5.
enum PregnancyStatus {
  pregnant('Pregnant'),
  postpartum('Postpartum'),
  breastfeeding('Breastfeeding'),
  none('None of these'),
  preferNot('Prefer not to say');

  const PregnancyStatus(this.label);
  final String label;

  /// "Prefer not to say" is treated cautiously, the same as the three
  /// answers that change the plan.
  bool get changesPlan => this != none;
}

/// Step 2 answers. For the multi-select questions, `none…` records an
/// explicit "None", which clears the set.
@immutable
class HealthSafety {
  const HealthSafety({
    this.acknowledgedDisclaimer = false,
    this.doctorLimits,
    this.conditions = const {},
    this.noConditions = false,
    this.painAreas = const {},
    this.painOther = '',
    this.noPain = false,
    this.mobility = const {},
    this.mobilityOther = '',
    this.noMobility = false,
    this.pregnancy,
    this.medication,
    this.eatingHistory,
  });

  final bool acknowledgedDisclaimer;
  final YesNoUnsure? doctorLimits;
  final Set<Condition> conditions;
  final bool noConditions;
  final Set<BodyArea> painAreas;
  final String painOther;
  final bool noPain;
  final Set<MobilityNeed> mobility;
  final String mobilityOther;
  final bool noMobility;
  final PregnancyStatus? pregnancy;
  final YesNoUnsure? medication;
  final YesNoPrefer? eatingHistory;

  HealthSafety copyWith({
    bool? acknowledgedDisclaimer,
    Object? doctorLimits = _unset,
    Set<Condition>? conditions,
    bool? noConditions,
    Set<BodyArea>? painAreas,
    String? painOther,
    bool? noPain,
    Set<MobilityNeed>? mobility,
    String? mobilityOther,
    bool? noMobility,
    Object? pregnancy = _unset,
    Object? medication = _unset,
    Object? eatingHistory = _unset,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return HealthSafety(
      acknowledgedDisclaimer: acknowledgedDisclaimer ?? this.acknowledgedDisclaimer,
      doctorLimits: pick(doctorLimits, this.doctorLimits),
      conditions: conditions ?? this.conditions,
      noConditions: noConditions ?? this.noConditions,
      painAreas: painAreas ?? this.painAreas,
      painOther: painOther ?? this.painOther,
      noPain: noPain ?? this.noPain,
      mobility: mobility ?? this.mobility,
      mobilityOther: mobilityOther ?? this.mobilityOther,
      noMobility: noMobility ?? this.noMobility,
      pregnancy: pick(pregnancy, this.pregnancy),
      medication: pick(medication, this.medication),
      eatingHistory: pick(eatingHistory, this.eatingHistory),
    );
  }
}
