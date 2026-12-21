import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;

import '../wizard_answers.dart' show MainGoal;

const Object _unset = Object();

/// Design doc 4.1.
enum PlanLength {
  weeks3('3 weeks', 3),
  weeks6('6 weeks', 6),
  weeks9('9 weeks', 9),
  weeks12('12 weeks', 12),
  months3('3 months', 13),
  months6('6 months', 26),
  months9('9 months', 39);

  const PlanLength(this.label, this.weeks);
  final String label;
  final int weeks;

  /// Plans of 6 weeks or more run in phases of about 3 weeks, each ending
  /// with a lighter week and a progress check.
  int get phases => weeks < 6 ? 1 : weeks ~/ 3;

  /// The length suggested for a main goal (design doc 4.1, "Recommended").
  static PlanLength recommendedFor(MainGoal? goal) => switch (goal) {
        MainGoal.mobility || MainGoal.health => PlanLength.weeks6,
        MainGoal.endurance => PlanLength.weeks9,
        _ => PlanLength.weeks12,
      };
}

enum Weekday {
  mon('Mon'),
  tue('Tue'),
  wed('Wed'),
  thu('Thu'),
  fri('Fri'),
  sat('Sat'),
  sun('Sun');

  const Weekday(this.label);
  final String label;

  /// A spread-out default set of workout days for each weekly count.
  static Set<Weekday> spreadFor(int count) => switch (count) {
        <= 2 => {mon, thu},
        3 => {mon, wed, fri},
        4 => {mon, tue, thu, fri},
        5 => {mon, tue, wed, thu, fri},
        6 => {mon, tue, wed, thu, fri, sat},
        _ => Weekday.values.toSet(),
      };
}

/// Design doc 4.5.
enum SessionLength {
  min15('15 min'),
  min20to30('20–30 min'),
  min30to45('30–45 min'),
  min45to60('45–60 min'),
  min60to90('60–90 min');

  const SessionLength(this.label);
  final String label;
}

/// Design doc 4.6.
enum WorkoutTime {
  earlyMorning('Early morning'),
  morning('Morning'),
  midday('Midday'),
  afternoon('Afternoon'),
  evening('Evening'),
  varies('It varies');

  const WorkoutTime(this.label);
  final String label;
}

/// Design doc 4.7.
enum RestDayStyle {
  activeRecovery('Active recovery (walk, stretch)'),
  fullRest('Full rest'),
  appDecides('Let the app decide');

  const RestDayStyle(this.label);
  final String label;
}

/// Design doc 4.8.
enum ScheduleConstraint {
  shiftWork('Shift work'),
  travel('Travel often'),
  kids('Kids at home'),
  changesWeekly('Schedule changes week to week');

  const ScheduleConstraint(this.label);
  final String label;
}

/// Step 4 answers.
@immutable
class PlanSchedule {
  const PlanSchedule({
    this.length,
    this.startDate,
    this.daysPerWeek = 3,
    this.days = const {Weekday.mon, Weekday.wed, Weekday.fri},
    this.sessionLength,
    this.workoutTime,
    this.workoutClock,
    this.restDays,
    this.constraints = const {},
    this.noConstraints = false,
  });

  /// Null until picked; the page shows the recommended length selected.
  final PlanLength? length;

  /// Null means "next Monday" (see [startOn]).
  final DateTime? startDate;
  final int daysPerWeek;
  final Set<Weekday> days;
  final SessionLength? sessionLength;
  final WorkoutTime? workoutTime;

  /// Optional exact workout time within [workoutTime].
  final TimeOfDay? workoutClock;
  final RestDayStyle? restDays;
  final Set<ScheduleConstraint> constraints;
  final bool noConstraints;

  bool get daysMatchCount => days.length == daysPerWeek;

  DateTime startOn(DateTime today) => startDate ?? nextMonday(today);

  /// The last day of the plan, given its length.
  /// Calendar-day math (not Duration) so daylight-saving changes can't
  /// shift the date.
  DateTime endOn(DateTime today, PlanLength length) {
    final start = startOn(today);
    return DateTime(start.year, start.month, start.day + length.weeks * 7 - 1);
  }

  /// The Monday after [today] (a week out if today is Monday).
  static DateTime nextMonday(DateTime today) {
    final daysAhead = (DateTime.monday - today.weekday + 7) % 7;
    return DateTime(today.year, today.month, today.day + (daysAhead == 0 ? 7 : daysAhead));
  }

  PlanSchedule copyWith({
    Object? length = _unset,
    Object? startDate = _unset,
    int? daysPerWeek,
    Set<Weekday>? days,
    Object? sessionLength = _unset,
    Object? workoutTime = _unset,
    Object? workoutClock = _unset,
    Object? restDays = _unset,
    Set<ScheduleConstraint>? constraints,
    bool? noConstraints,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return PlanSchedule(
      length: pick(length, this.length),
      startDate: pick(startDate, this.startDate),
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      days: days ?? this.days,
      sessionLength: pick(sessionLength, this.sessionLength),
      workoutTime: pick(workoutTime, this.workoutTime),
      workoutClock: pick(workoutClock, this.workoutClock),
      restDays: pick(restDays, this.restDays),
      constraints: constraints ?? this.constraints,
      noConstraints: noConstraints ?? this.noConstraints,
    );
  }
}
