import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('weekly reward', () {
    test('needs all but one planned workout', () {
      expect(RewardRules.workoutsNeeded(2), 1);
      expect(RewardRules.workoutsNeeded(3), 2);
      expect(RewardRules.workoutsNeeded(4), 3);
      expect(RewardRules.workoutsNeeded(7), 6);
    });

    test('also needs 5 check-ins', () {
      expect(RewardRules.weeklyEarned(planned: 3, done: 2, checkIns: 5), isTrue);
      expect(RewardRules.weeklyEarned(planned: 3, done: 2, checkIns: 4), isFalse);
      expect(RewardRules.weeklyEarned(planned: 3, done: 1, checkIns: 7), isFalse);
    });
  });

  test('3-week plans skip the phase tier', () {
    expect(RewardRules.hasPhaseTier(PlanLength.weeks3), isFalse);
    expect(RewardRules.hasPhaseTier(PlanLength.weeks6), isTrue);
  });

  test('a comeback is a return after 3 to 6 days away', () {
    expect(RewardRules.isComeback(2), isFalse);
    expect(RewardRules.isComeback(3), isTrue);
    expect(RewardRules.isComeback(6), isTrue);
    expect(RewardRules.isComeback(7), isFalse);
  });

  group('what counts', () {
    test('sleep and steps are off by default', () {
      final signals = const RewardPrefs().effectiveSignals(gentleMode: false);
      expect(signals, isNot(contains(RewardSignal.sleep)));
      expect(signals, isNot(contains(RewardSignal.steps)));
      expect(signals, contains(RewardSignal.workouts));
    });

    test('Gentle mode never counts meals on plan', () {
      final picked = const RewardPrefs(
        signals: {RewardSignal.mealsOnPlan, RewardSignal.workouts},
      ).effectiveSignals(gentleMode: true);
      expect(picked, {RewardSignal.workouts});
    });
  });

  group('reward ideas', () {
    test('free budget only shows free ideas', () {
      final ideas = ideasFor(RewardTier.finish, RewardBudget.freeOnly, gentleMode: false);
      expect(ideas.every((i) => i.cost == 0), isTrue);
    });

    test('big-for-the-finish keeps weekly ideas small', () {
      final weekly = ideasFor(RewardTier.weekly, RewardBudget.bigFinish, gentleMode: false);
      final finish = ideasFor(RewardTier.finish, RewardBudget.bigFinish, gentleMode: false);
      expect(weekly.every((i) => i.cost <= 1), isTrue);
      expect(finish.any((i) => i.cost == 3), isTrue);
    });

    test('Gentle mode suggests no food', () {
      for (final tier in RewardTier.values) {
        expect(ideasFor(tier, null, gentleMode: true).any((i) => i.isFood), isFalse);
      }
    });
  });

  test('rewards are stored per tier', () {
    final prefs = const RewardPrefs()
        .withReward(RewardTier.weekly, 'New playlist')
        .withReward(RewardTier.finish, 'Weekend away');
    expect(prefs.rewardFor(RewardTier.weekly), 'New playlist');
    expect(prefs.rewardFor(RewardTier.phase), '');
    expect(prefs.rewardFor(RewardTier.finish), 'Weekend away');
  });
}
