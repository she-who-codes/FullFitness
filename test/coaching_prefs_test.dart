import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('ranking motivations', () {
    test('taps add in order, up to 3', () {
      var c = const CoachingPrefs();
      c = c.toggleMotivation(Motivation.health);
      c = c.toggleMotivation(Motivation.family);
      c = c.toggleMotivation(Motivation.progress);
      c = c.toggleMotivation(Motivation.confidence);
      expect(c.motivations, [Motivation.health, Motivation.family, Motivation.progress]);
    });

    test('removing one moves the rest up', () {
      final c = const CoachingPrefs(
        motivations: [Motivation.health, Motivation.family, Motivation.progress],
      ).toggleMotivation(Motivation.health);
      expect(c.motivations, [Motivation.family, Motivation.progress]);
    });
  });

  group('Gentle mode', () {
    test('no tough love; falls back to Coach', () {
      const c = CoachingPrefs(style: CoachStyle.toughLove);
      expect(c.effectiveStyle(gentleMode: true), CoachStyle.coach);
      expect(c.effectiveStyle(gentleMode: false), CoachStyle.toughLove);
    });

    test('weigh-ins default to Never and are never daily', () {
      expect(const CoachingPrefs().effectiveWeighIn(gentleMode: true), WeighIn.never);
      expect(
        const CoachingPrefs(weighIn: WeighIn.daily).effectiveWeighIn(gentleMode: true),
        WeighIn.weekly,
      );
      expect(
        const CoachingPrefs(weighIn: WeighIn.everyTwoWeeks).effectiveWeighIn(gentleMode: true),
        WeighIn.everyTwoWeeks,
      );
    });

    test('check-ins skip meals on plan', () {
      final items = const CoachingPrefs().effectiveCheckInItems(gentleMode: true);
      expect(items, isNot(contains(CheckInItem.mealsOnPlan)));
      expect(items, contains(CheckInItem.mood));
    });

    test('appearance-based motivations and motivators are dropped', () {
      const c = CoachingPrefs(
        motivations: [Motivation.looks, Motivation.health],
        motivators: {Motivator.beforeAfter, Motivator.dailyQuote},
      );
      expect(c.effectiveMotivations(gentleMode: true), [Motivation.health]);
      expect(c.effectiveMotivators(gentleMode: true), {Motivator.dailyQuote});
    });
  });

  test('defaults', () {
    const c = CoachingPrefs();
    expect(c.effectiveWeighIn(gentleMode: false), WeighIn.weekly);
    expect(c.effectiveCheckInItems(gentleMode: false), CheckInItem.values.toSet());
    expect(c.effectiveReviewDay, Weekday.sun);
  });

  test('check-in times', () {
    expect(CheckInWhen.both.hasMorning && CheckInWhen.both.hasEvening, isTrue);
    expect(CheckInWhen.morning.hasEvening, isFalse);
  });
}
