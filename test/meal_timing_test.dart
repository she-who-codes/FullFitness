import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/safety/safety_profile.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

const noon = TimeOfDay(hour: 12, minute: 0);

MealTiming sixteenEight({TimeOfDay? start = noon, PreWorkoutFood? pre = PreWorkoutFood.yes}) =>
    MealTiming(
      fasting: FastingInterest.wantToTry,
      schedule: FastingSchedule.sixteenEight,
      windowStart: start,
      preWorkout: pre,
    );

void main() {
  group('eating window', () {
    test('no fasting means no window', () {
      expect(const MealTiming().windowHours, isNull);
    });

    test('16:8 is an 8-hour window', () {
      expect(sixteenEight().windowHours, 8);
    });

    test('custom uses the typed hours', () {
      const timing = MealTiming(
        fasting: FastingInterest.already,
        schedule: FastingSchedule.custom,
        customWindowHours: 10,
      );
      expect(timing.windowHours, 10);
    });

    test('5:2 has no daily window', () {
      const timing = MealTiming(
        fasting: FastingInterest.already,
        schedule: FastingSchedule.fiveTwo,
      );
      expect(timing.windowHours, isNull);
    });
  });

  group('timing rule', () {
    test('early-morning workout before a noon window is flagged', () {
      expect(sixteenEight().workoutOutsideWindow(WorkoutTime.earlyMorning), isTrue);
    });

    test('afternoon workout inside a noon–8 pm window is fine', () {
      expect(sixteenEight().workoutOutsideWindow(WorkoutTime.afternoon), isFalse);
    });

    test('fasted workouts are never flagged', () {
      final timing = sixteenEight(pre: PreWorkoutFood.fastedOk);
      expect(timing.workoutOutsideWindow(WorkoutTime.earlyMorning), isNull);
    });

    test('"It varies" cannot be checked', () {
      expect(sixteenEight().workoutOutsideWindow(WorkoutTime.varies), isNull);
    });

    test('a window that runs past midnight wraps correctly', () {
      final timing = sixteenEight(start: const TimeOfDay(hour: 20, minute: 0));
      // 8 pm to 4 am: a 6 am workout is outside, nothing in the window.
      expect(timing.workoutOutsideWindow(WorkoutTime.earlyMorning), isTrue);
    });

    test('the suggested start leaves an hour to eat', () {
      final start = sixteenEight().windowStartForWorkout(WorkoutTime.earlyMorning);
      expect(start, const TimeOfDay(hour: 5, minute: 0));
    });

    test('moving the window start clears the flag', () {
      final timing = sixteenEight();
      final fixed = timing.copyWith(
        windowStart: timing.windowStartForWorkout(WorkoutTime.earlyMorning),
      );
      expect(fixed.workoutOutsideWindow(WorkoutTime.earlyMorning), isFalse);
    });
  });

  group('who sees fasting', () {
    final today = DateTime(2026, 12, 21);

    test('minors do not', () {
      final safety = SafetyProfile.from(
        WizardAnswers(aboutYou: AboutYou(birthDate: DateTime(2012, 1, 1))),
        today,
      );
      expect(safety.allowFasting, isFalse);
    });

    test('adults with no flags do', () {
      final safety = SafetyProfile.from(
        WizardAnswers(aboutYou: AboutYou(birthDate: DateTime(1990, 1, 1))),
        today,
      );
      expect(safety.allowFasting, isTrue);
    });
  });
}
