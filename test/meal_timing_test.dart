import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/safety/safety_profile.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

const noon = TimeOfDay(hour: 12, minute: 0);

MealTiming sixteenEight({TimeOfDay start = noon, PreWorkoutFood? pre = PreWorkoutFood.yes}) =>
    MealTiming(fasting: FastingInterest.wantToTry, preWorkout: pre)
        .withStart(start)
        .withSchedule(FastingSchedule.sixteenEight);

void main() {
  group('eating window', () {
    test('no fasting means no window', () {
      expect(const MealTiming().windowMinutes, isNull);
    });

    test('a preset fills in the end time from the start', () {
      final timing = sixteenEight();
      expect(timing.windowStart, noon);
      expect(timing.windowEnd, const TimeOfDay(hour: 20, minute: 0));
      expect(timing.windowMinutes, 8 * 60);
    });

    test('a preset with no start yet starts at noon', () {
      final timing = const MealTiming(fasting: FastingInterest.already)
          .withSchedule(FastingSchedule.fourteenTen);
      expect(timing.windowStart, noon);
      expect(timing.windowEnd, const TimeOfDay(hour: 22, minute: 0));
    });

    test('moving the start keeps the length', () {
      final timing = sixteenEight().withStart(const TimeOfDay(hour: 10, minute: 30));
      expect(timing.windowEnd, const TimeOfDay(hour: 18, minute: 30));
      expect(timing.schedule, FastingSchedule.sixteenEight);
    });

    test('an end time that matches no preset makes the schedule Custom', () {
      final timing = sixteenEight().withEnd(const TimeOfDay(hour: 19, minute: 30));
      expect(timing.schedule, FastingSchedule.custom);
      expect(timing.windowMinutes, 7 * 60 + 30);
    });

    test('an end time that matches a preset picks that preset', () {
      final timing = sixteenEight().withEnd(const TimeOfDay(hour: 22, minute: 0));
      expect(timing.schedule, FastingSchedule.fourteenTen);
    });

    test('a window can run past midnight', () {
      final timing = sixteenEight().withStart(const TimeOfDay(hour: 20, minute: 0));
      expect(timing.windowEnd, const TimeOfDay(hour: 4, minute: 0));
      expect(timing.windowMinutes, 8 * 60);
    });

    test('5:2 has no daily window', () {
      final timing = sixteenEight().withSchedule(FastingSchedule.fiveTwo);
      expect(timing.hasDailyWindow, isFalse);
      expect(timing.windowMinutes, isNull);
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

    test('an exact workout time is used over the band', () {
      // Band says afternoon (3 pm, inside noon–8 pm), but they train at 9 pm.
      final timing = sixteenEight();
      expect(
        timing.workoutOutsideWindow(
          WorkoutTime.afternoon,
          exact: const TimeOfDay(hour: 21, minute: 0),
        ),
        isTrue,
      );
    });

    test('the suggested start leaves an hour to eat', () {
      final start = sixteenEight().windowStartForWorkout(WorkoutTime.earlyMorning);
      expect(start, const TimeOfDay(hour: 5, minute: 0));
    });

    test('moving the window start clears the flag', () {
      final timing = sixteenEight();
      final fixed = timing.withStart(timing.windowStartForWorkout(WorkoutTime.earlyMorning)!);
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
