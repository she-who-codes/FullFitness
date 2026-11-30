import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('nextMonday', () {
    test('from a Monday goes a week out', () {
      expect(PlanSchedule.nextMonday(DateTime(2026, 11, 30)), DateTime(2026, 12, 7));
    });

    test('from a Wednesday goes to the coming Monday', () {
      expect(PlanSchedule.nextMonday(DateTime(2026, 12, 2)), DateTime(2026, 12, 7));
    });

    test('from a Sunday goes to the next day', () {
      expect(PlanSchedule.nextMonday(DateTime(2026, 12, 6)), DateTime(2026, 12, 7));
    });
  });

  group('PlanLength', () {
    test('recommended length follows the main goal', () {
      expect(PlanLength.recommendedFor(MainGoal.loseFat), PlanLength.weeks12);
      expect(PlanLength.recommendedFor(MainGoal.endurance), PlanLength.weeks9);
      expect(PlanLength.recommendedFor(MainGoal.mobility), PlanLength.weeks6);
      expect(PlanLength.recommendedFor(null), PlanLength.weeks12);
    });

    test('phases are about 3 weeks', () {
      expect(PlanLength.weeks3.phases, 1);
      expect(PlanLength.weeks12.phases, 4);
      expect(PlanLength.months6.phases, 8);
    });

    test('answers fall back to the recommended length', () {
      const answers = WizardAnswers(mainGoal: MainGoal.endurance);
      expect(answers.planLength, PlanLength.weeks9);
      final chosen = answers.copyWith(
        schedule: const PlanSchedule(length: PlanLength.months3),
      );
      expect(chosen.planLength, PlanLength.months3);
    });
  });

  group('schedule', () {
    test('a 12-week plan starting Dec 7 ends Feb 28', () {
      final schedule = PlanSchedule(startDate: DateTime(2026, 12, 7));
      expect(
        schedule.endOn(DateTime(2026, 11, 30), PlanLength.weeks12),
        DateTime(2027, 2, 28),
      );
    });

    test('a plan crossing the March clock change still ends on the right day', () {
      final schedule = PlanSchedule(startDate: DateTime(2027, 3, 1));
      expect(
        schedule.endOn(DateTime(2027, 2, 20), PlanLength.weeks3),
        DateTime(2027, 3, 21),
      );
    });

    test('spread days match the count', () {
      for (var count = 2; count <= 7; count++) {
        expect(Weekday.spreadFor(count).length, count);
      }
    });

    test('days must match days per week', () {
      const schedule = PlanSchedule(daysPerWeek: 4);
      expect(schedule.daysMatchCount, isFalse);
      expect(
        schedule.copyWith(days: Weekday.spreadFor(4)).daysMatchCount,
        isTrue,
      );
    });
  });
}
