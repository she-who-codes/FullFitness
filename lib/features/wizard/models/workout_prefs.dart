import 'package:flutter/foundation.dart';

const Object _unset = Object();

/// Design doc 6.1.
enum Experience {
  newcomer('New', 'Never or rarely'),
  beginner('Beginner', 'Under 6 months consistent'),
  intermediate('Intermediate', '6 months to 2 years'),
  advanced('Advanced', '2+ years');

  const Experience(this.label, this.detail);
  final String label;
  final String detail;
}

/// Design doc 6.2.
enum CurrentFrequency {
  none('Not at all'),
  oneToTwo('1–2× a week'),
  threeToFour('3–4× a week'),
  fivePlus('5+× a week');

  const CurrentFrequency(this.label);
  final String label;
}

/// Design doc 6.4 (also offered in 6.5).
enum WorkoutStyle {
  strength('Strength training'),
  hiit('HIIT'),
  circuits('Circuits'),
  calisthenics('Calisthenics'),
  running('Running'),
  walking('Walking'),
  cycling('Cycling'),
  swimming('Swimming'),
  rowing('Rowing'),
  yoga('Yoga'),
  pilates('Pilates'),
  mobility('Mobility and stretching'),
  sports('Sports'),
  dance('Dance'),
  martialArts('Martial arts or boxing');

  const WorkoutStyle(this.label);
  final String label;
}

/// Design doc 6.5 — extra things to avoid beyond whole styles.
enum AvoidExtra {
  jumping('Burpees and jumping'),
  floorWork('Floor work'),
  longCardio('Long cardio');

  const AvoidExtra(this.label);
  final String label;
}

/// Design doc 6.6.
enum TrainingSplit {
  fullBody('Full body each session'),
  upperLower('Upper / lower'),
  pushPullLegs('Push / pull / legs'),
  appChooses('Let the app choose');

  const TrainingSplit(this.label);
  final String label;
}

/// Design doc 6.7.
enum Variety {
  same('Same workouts each week', 'Easy to track progress'),
  mixed('Mix it up', 'New workouts often'),
  balanced('Balance of both', null);

  const Variety(this.label, this.detail);
  final String label;
  final String? detail;
}

/// Design doc 6.8.
enum Intensity {
  gentle('Gentle'),
  challenging('Challenging'),
  pushHard('Push me hard');

  const Intensity(this.label);
  final String label;
}

/// Design doc 6.9.
enum ExplainFormat {
  video('Video demos'),
  written('Written steps'),
  audio('Audio cues during the workout');

  const ExplainFormat(this.label);
  final String label;
}

/// The four baseline tests in the fitness check (6.3).
enum FitnessTest { pushUps, squats, plank, mile }

enum PushUpStyle {
  wall('Against a wall'),
  knee('From knees'),
  full('Full');

  const PushUpStyle(this.label);
  final String label;
}

enum SquatStyle {
  bodyweight('Bodyweight squats'),
  chair('Chair squats (sit down, stand up)');

  const SquatStyle(this.label);
  final String label;
}

enum MileMode {
  walk('Walk'),
  run('Run');

  const MileMode(this.label);
  final String label;
}

/// Baseline results for the progress tests (design doc 6.3). Required
/// before the first progress test, not during setup: "Do it later" is
/// allowed. A test counts as answered when it has a result or was marked
/// "Can't do this one".
@immutable
class FitnessCheck {
  const FitnessCheck({
    this.later = false,
    this.pushUps,
    this.pushUpStyle = PushUpStyle.knee,
    this.squats,
    this.squatStyle = SquatStyle.bodyweight,
    this.plankSeconds,
    this.mileSeconds,
    this.mileMode = MileMode.walk,
    this.skipped = const {},
  });

  /// "Do it later": the check waits until before the first progress test.
  final bool later;
  final int? pushUps;
  final PushUpStyle pushUpStyle;
  final SquatStyle squatStyle;

  /// Bodyweight squats in 60 seconds.
  final int? squats;
  final int? plankSeconds;

  /// Time for 1 mile (1.6 km).
  final int? mileSeconds;
  final MileMode mileMode;
  final Set<FitnessTest> skipped;

  bool hasResult(FitnessTest test) => switch (test) {
        FitnessTest.pushUps => pushUps != null,
        FitnessTest.squats => squats != null,
        FitnessTest.plank => plankSeconds != null,
        FitnessTest.mile => mileSeconds != null,
      };

  bool isAnswered(FitnessTest test) => skipped.contains(test) || hasResult(test);

  bool get isComplete => FitnessTest.values.every(isAnswered);

  /// Setup can move on: the check is done, or put off until later.
  bool get canFinishSetup => later || isComplete;

  /// Safer versions for people whose health answers call for care: wall
  /// or knee push-ups, chair squats, and a walk instead of a run.
  FitnessCheck saferVersions() => copyWith(
        pushUpStyle: pushUpStyle == PushUpStyle.full ? PushUpStyle.knee : pushUpStyle,
        squatStyle: SquatStyle.chair,
        mileMode: MileMode.walk,
      );

  FitnessCheck copyWith({
    bool? later,
    Object? pushUps = _unset,
    PushUpStyle? pushUpStyle,
    SquatStyle? squatStyle,
    Object? squats = _unset,
    Object? plankSeconds = _unset,
    Object? mileSeconds = _unset,
    MileMode? mileMode,
    Set<FitnessTest>? skipped,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return FitnessCheck(
      later: later ?? this.later,
      pushUps: pick(pushUps, this.pushUps),
      pushUpStyle: pushUpStyle ?? this.pushUpStyle,
      squatStyle: squatStyle ?? this.squatStyle,
      squats: pick(squats, this.squats),
      plankSeconds: pick(plankSeconds, this.plankSeconds),
      mileSeconds: pick(mileSeconds, this.mileSeconds),
      mileMode: mileMode ?? this.mileMode,
      skipped: skipped ?? this.skipped,
    );
  }
}

/// Step 6 answers.
@immutable
class WorkoutPrefs {
  const WorkoutPrefs({
    this.experience,
    this.frequency,
    this.enjoy = const {},
    this.avoidStyles = const {},
    this.avoidExtras = const {},
    this.noAvoid = false,
    this.fitnessCheck = const FitnessCheck(),
    this.split,
    this.variety,
    this.intensity,
    this.explain = const {},
  });

  final Experience? experience;
  final CurrentFrequency? frequency;
  final Set<WorkoutStyle> enjoy;
  final Set<WorkoutStyle> avoidStyles;
  final Set<AvoidExtra> avoidExtras;
  final bool noAvoid;
  final FitnessCheck fitnessCheck;
  final TrainingSplit? split;
  final Variety? variety;
  final Intensity? intensity;
  final Set<ExplainFormat> explain;

  /// Marking a style as enjoyed takes it off the avoid list, and the
  /// other way round, so the two lists never contradict each other.
  WorkoutPrefs toggleEnjoy(WorkoutStyle style, bool on) {
    final enjoyNext = {...enjoy};
    final avoidNext = {...avoidStyles};
    if (on) {
      enjoyNext.add(style);
      avoidNext.remove(style);
    } else {
      enjoyNext.remove(style);
    }
    return copyWith(enjoy: enjoyNext, avoidStyles: avoidNext);
  }

  WorkoutPrefs toggleAvoid(WorkoutStyle style, bool on) {
    final enjoyNext = {...enjoy};
    final avoidNext = {...avoidStyles};
    if (on) {
      avoidNext.add(style);
      enjoyNext.remove(style);
    } else {
      avoidNext.remove(style);
    }
    return copyWith(enjoy: enjoyNext, avoidStyles: avoidNext, noAvoid: false);
  }

  WorkoutPrefs copyWith({
    Object? experience = _unset,
    Object? frequency = _unset,
    Set<WorkoutStyle>? enjoy,
    Set<WorkoutStyle>? avoidStyles,
    Set<AvoidExtra>? avoidExtras,
    bool? noAvoid,
    FitnessCheck? fitnessCheck,
    Object? split = _unset,
    Object? variety = _unset,
    Object? intensity = _unset,
    Set<ExplainFormat>? explain,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return WorkoutPrefs(
      experience: pick(experience, this.experience),
      frequency: pick(frequency, this.frequency),
      enjoy: enjoy ?? this.enjoy,
      avoidStyles: avoidStyles ?? this.avoidStyles,
      avoidExtras: avoidExtras ?? this.avoidExtras,
      noAvoid: noAvoid ?? this.noAvoid,
      fitnessCheck: fitnessCheck ?? this.fitnessCheck,
      split: pick(split, this.split),
      variety: pick(variety, this.variety),
      intensity: pick(intensity, this.intensity),
      explain: explain ?? this.explain,
    );
  }
}
