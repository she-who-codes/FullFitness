import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/foundation.dart';

import 'plan_schedule.dart' show WorkoutTime;

const Object _unset = Object();

/// Design doc 8.3.
enum FastingInterest {
  no('No'),
  already('I already fast'),
  wantToTry("I'd like to try");

  const FastingInterest(this.label);
  final String label;
}

/// Design doc 8.4. [windowHours] is the daily eating window.
enum FastingSchedule {
  twelveTwelve('12:12', 'Starter: eat within 12 hours', 12),
  fourteenTen('14:10', 'Eat within 10 hours', 10),
  sixteenEight('16:8', 'Eat within 8 hours', 8),
  eighteenSix('18:6', 'Eat within 6 hours', 6),
  fiveTwo('5:2', 'Two lighter days a week, no daily window', null),
  custom('Custom', 'Set your own start and end times', null);

  const FastingSchedule(this.label, this.detail, this.windowHours);
  final String label;
  final String detail;
  final int? windowHours;

  /// What "Help me choose" picks: the gentlest daily schedule.
  static const recommendedStart = twelveTwelve;

  /// The preset whose window is exactly [minutes] long, else [custom].
  static FastingSchedule forWindow(int minutes) => values.firstWhere(
        (s) => s.windowHours != null && s.windowHours! * 60 == minutes,
        orElse: () => custom,
      );
}

/// Design doc 8.8.
enum PreWorkoutFood {
  yes('Yes, I need to eat first'),
  fastedOk('Fasted workouts are fine'),
  notSure('Not sure');

  const PreWorkoutFood(this.label);
  final String label;
}

/// Design doc 8.9 — a meal that always happens at a set time.
@immutable
class FixedMeal {
  const FixedMeal(this.name, this.time);
  final String name;
  final TimeOfDay time;
}

/// Minutes since midnight, for comparing times.
int minutesOf(TimeOfDay t) => t.hour * 60 + t.minute;

TimeOfDay timeFromMinutes(int minutes) {
  final m = ((minutes % 1440) + 1440) % 1440;
  return TimeOfDay(hour: m ~/ 60, minute: m % 60);
}

/// Rough clock time for each workout time band (Step 4.6). "It varies" has none.
TimeOfDay? typicalTimeOf(WorkoutTime? band) => switch (band) {
      WorkoutTime.earlyMorning => const TimeOfDay(hour: 6, minute: 0),
      WorkoutTime.morning => const TimeOfDay(hour: 8, minute: 0),
      WorkoutTime.midday => const TimeOfDay(hour: 12, minute: 0),
      WorkoutTime.afternoon => const TimeOfDay(hour: 15, minute: 0),
      WorkoutTime.evening => const TimeOfDay(hour: 18, minute: 0),
      _ => null,
    };

/// Step 8 answers.
@immutable
class MealTiming {
  const MealTiming({
    this.wake,
    this.bed,
    this.weekendDifferent = false,
    this.weekendWake,
    this.weekendBed,
    this.fasting,
    this.schedule,
    this.windowStart,
    this.windowEnd,
    this.mealsPerDay,
    this.snacks,
    this.preWorkout,
    this.fixedMeals = const [],
  });

  final TimeOfDay? wake;
  final TimeOfDay? bed;
  final bool weekendDifferent;
  final TimeOfDay? weekendWake;
  final TimeOfDay? weekendBed;
  final FastingInterest? fasting;
  final FastingSchedule? schedule;

  /// The person's own eating window. A schedule pre-fills these; editing
  /// either time keeps them, and a length that matches no preset makes the
  /// schedule Custom.
  final TimeOfDay? windowStart;
  final TimeOfDay? windowEnd;
  final int? mealsPerDay;
  final int? snacks;
  final PreWorkoutFood? preWorkout;
  final List<FixedMeal> fixedMeals;

  bool get wantsFasting =>
      fasting == FastingInterest.already || fasting == FastingInterest.wantToTry;

  bool get hasDailyWindow =>
      wantsFasting && schedule != null && schedule != FastingSchedule.fiveTwo;

  /// Length of the daily eating window in minutes, or null when there isn't
  /// one (no fasting, 5:2, nothing picked yet).
  int? get windowMinutes {
    if (!hasDailyWindow) return null;
    final start = windowStart;
    final end = windowEnd;
    if (start != null && end != null) {
      final length = (minutesOf(end) - minutesOf(start)) % 1440;
      return length == 0 ? null : length;
    }
    final hours = schedule?.windowHours;
    return hours == null ? null : hours * 60;
  }

  static const _defaultStart = TimeOfDay(hour: 12, minute: 0);

  /// Picks a schedule. Presets fill in the end time from the start time
  /// (noon if none yet); Custom and 5:2 keep whatever times are set.
  MealTiming withSchedule(FastingSchedule picked) {
    final hours = picked.windowHours;
    if (hours == null) return copyWith(schedule: picked);
    final start = windowStart ?? _defaultStart;
    return copyWith(
      schedule: picked,
      windowStart: start,
      windowEnd: timeFromMinutes(minutesOf(start) + hours * 60),
    );
  }

  /// Moves the start time, keeping the window's length.
  MealTiming withStart(TimeOfDay start) {
    final length = windowMinutes ?? (schedule?.windowHours ?? 8) * 60;
    return copyWith(
      windowStart: start,
      windowEnd: timeFromMinutes(minutesOf(start) + length),
    );
  }

  /// Sets the end time. The schedule follows the new length.
  MealTiming withEnd(TimeOfDay end) {
    final start = windowStart ?? _defaultStart;
    final length = (minutesOf(end) - minutesOf(start)) % 1440;
    return copyWith(
      windowStart: start,
      windowEnd: end,
      schedule: FastingSchedule.forWindow(length),
    );
  }

  /// Design doc timing rule: someone who must eat before training, with a
  /// workout time that falls outside their eating window. Null when it can't
  /// be told (no window, no start time, or the workout time varies).
  /// [exact] is the person's own workout time; without it the band's
  /// typical time is used.
  bool? workoutOutsideWindow(WorkoutTime? band, {TimeOfDay? exact}) {
    final length = windowMinutes;
    final start = windowStart;
    final workout = exact ?? typicalTimeOf(band);
    if (preWorkout != PreWorkoutFood.yes || length == null || start == null || workout == null) {
      return null;
    }
    final sinceStart = (minutesOf(workout) - minutesOf(start)) % 1440;
    return sinceStart > length;
  }

  /// A window start that leaves an hour to eat before the workout.
  TimeOfDay? windowStartForWorkout(WorkoutTime? band, {TimeOfDay? exact}) {
    final workout = exact ?? typicalTimeOf(band);
    return workout == null ? null : timeFromMinutes(minutesOf(workout) - 60);
  }

  MealTiming copyWith({
    Object? wake = _unset,
    Object? bed = _unset,
    bool? weekendDifferent,
    Object? weekendWake = _unset,
    Object? weekendBed = _unset,
    Object? fasting = _unset,
    Object? schedule = _unset,
    Object? windowStart = _unset,
    Object? windowEnd = _unset,
    Object? mealsPerDay = _unset,
    Object? snacks = _unset,
    Object? preWorkout = _unset,
    List<FixedMeal>? fixedMeals,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return MealTiming(
      wake: pick(wake, this.wake),
      bed: pick(bed, this.bed),
      weekendDifferent: weekendDifferent ?? this.weekendDifferent,
      weekendWake: pick(weekendWake, this.weekendWake),
      weekendBed: pick(weekendBed, this.weekendBed),
      fasting: pick(fasting, this.fasting),
      schedule: pick(schedule, this.schedule),
      windowStart: pick(windowStart, this.windowStart),
      windowEnd: pick(windowEnd, this.windowEnd),
      mealsPerDay: pick(mealsPerDay, this.mealsPerDay),
      snacks: pick(snacks, this.snacks),
      preWorkout: pick(preWorkout, this.preWorkout),
      fixedMeals: fixedMeals ?? this.fixedMeals,
    );
  }
}
