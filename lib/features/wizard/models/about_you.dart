import 'package:flutter/foundation.dart';

const Object _unset = Object();

enum Units { imperial, metric }

/// Design doc 1.4 — only used to pick the calorie formula.
enum CalorieSex {
  female('Female'),
  male('Male'),
  unspecified('Prefer not to say');

  const CalorieSex(this.label);
  final String label;
}

/// Design doc 1.7.
enum ActivityLevel {
  sitting('Mostly sitting', 'Desk job'),
  light('Lightly active', 'On my feet some'),
  active('Active', 'On my feet most of the day'),
  veryActive('Very active', 'Physical labor');

  const ActivityLevel(this.label, this.example);
  final String label;
  final String example;
}

/// Design doc 1.8.
enum SleepBand {
  under5('Under 5 h'),
  fiveToSix('5–6 h'),
  sixToSeven('6–7 h'),
  sevenToEight('7–8 h'),
  eightPlus('8 h+');

  const SleepBand(this.label);
  final String label;
}

/// Design doc 1.9.
enum StressLevel {
  low('Low'),
  moderate('Moderate'),
  high('High');

  const StressLevel(this.label);
  final String label;
}

/// Step 1 answers. Body measurements are stored in metric whatever the
/// person's display units.
@immutable
class AboutYou {
  const AboutYou({
    this.name = '',
    this.birthDate,
    this.units = Units.imperial,
    this.sex,
    this.heightCm,
    this.weightKg,
    this.waistCm,
    this.activity,
    this.sleep,
    this.stress,
  });

  final String name;
  final DateTime? birthDate;
  final Units units;
  final CalorieSex? sex;
  final double? heightCm;
  final double? weightKg;
  final double? waistCm;
  final ActivityLevel? activity;
  final SleepBand? sleep;
  final StressLevel? stress;

  /// Whole years old on [today], or null before a birth date is given.
  int? ageOn(DateTime today) {
    final born = birthDate;
    if (born == null) return null;
    var age = today.year - born.year;
    final beforeBirthday = today.month < born.month ||
        (today.month == born.month && today.day < born.day);
    if (beforeBirthday) age--;
    return age;
  }

  AboutYou copyWith({
    String? name,
    Object? birthDate = _unset,
    Units? units,
    Object? sex = _unset,
    Object? heightCm = _unset,
    Object? weightKg = _unset,
    Object? waistCm = _unset,
    Object? activity = _unset,
    Object? sleep = _unset,
    Object? stress = _unset,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return AboutYou(
      name: name ?? this.name,
      birthDate: pick(birthDate, this.birthDate),
      units: units ?? this.units,
      sex: pick(sex, this.sex),
      heightCm: pick(heightCm, this.heightCm),
      weightKg: pick(weightKg, this.weightKg),
      waistCm: pick(waistCm, this.waistCm),
      activity: pick(activity, this.activity),
      sleep: pick(sleep, this.sleep),
      stress: pick(stress, this.stress),
    );
  }
}

/// Unit conversions used by the About you pages.
class Convert {
  Convert._();

  static const cmPerInch = 2.54;
  static const kgPerPound = 0.45359237;

  static double feetInchesToCm(double feet, double inches) =>
      (feet * 12 + inches) * cmPerInch;

  /// Whole feet and rounded inches, e.g. 175 cm → (5, 9).
  static (int feet, int inches) cmToFeetInches(double cm) {
    final totalInches = (cm / cmPerInch).round();
    return (totalInches ~/ 12, totalInches % 12);
  }

  static double poundsToKg(double pounds) => pounds * kgPerPound;
  static double kgToPounds(double kg) => kg / kgPerPound;
  static double inchesToCm(double inches) => inches * cmPerInch;
  static double cmToInches(double cm) => cm / cmPerInch;
}
