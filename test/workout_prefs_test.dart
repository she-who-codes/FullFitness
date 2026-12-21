import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/safety/safety_profile.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('FitnessCheck', () {
    test('starts incomplete', () {
      expect(const FitnessCheck().isComplete, isFalse);
    });

    test('complete when every test has a result or is skipped', () {
      const check = FitnessCheck(
        pushUps: 12,
        squats: 30,
        plankSeconds: 45,
        skipped: {FitnessTest.mile},
      );
      expect(check.isComplete, isTrue);
    });

    test('one missing test keeps it incomplete', () {
      const check = FitnessCheck(pushUps: 12, squats: 30, plankSeconds: 45);
      expect(check.isAnswered(FitnessTest.mile), isFalse);
      expect(check.isComplete, isFalse);
    });

    test('skipping everything still counts as answered', () {
      final check = FitnessCheck(skipped: FitnessTest.values.toSet());
      expect(check.isComplete, isTrue);
    });
  });

  group('enjoy and avoid never overlap', () {
    test('avoiding a style removes it from enjoyed', () {
      final prefs = const WorkoutPrefs()
          .toggleEnjoy(WorkoutStyle.running, true)
          .toggleAvoid(WorkoutStyle.running, true);
      expect(prefs.enjoy, isNot(contains(WorkoutStyle.running)));
      expect(prefs.avoidStyles, contains(WorkoutStyle.running));
    });

    test('enjoying a style removes it from avoided', () {
      final prefs = const WorkoutPrefs()
          .toggleAvoid(WorkoutStyle.yoga, true)
          .toggleEnjoy(WorkoutStyle.yoga, true);
      expect(prefs.avoidStyles, isNot(contains(WorkoutStyle.yoga)));
      expect(prefs.enjoy, contains(WorkoutStyle.yoga));
    });

    test('avoiding something clears "Nothing to avoid"', () {
      final prefs = const WorkoutPrefs(noAvoid: true).toggleAvoid(WorkoutStyle.hiit, true);
      expect(prefs.noAvoid, isFalse);
    });
  });

  group('startingIntensity', () {
    final today = DateTime(2026, 12, 21);
    final adult = AboutYou(birthDate: DateTime(1990, 1, 1));

    test('no flags: the person\'s choice, defaulting to Challenging', () {
      final safety = SafetyProfile.from(WizardAnswers(aboutYou: adult), today);
      expect(safety.startingIntensity(Intensity.pushHard), Intensity.pushHard);
      expect(safety.startingIntensity(null), Intensity.challenging);
    });

    test('a clearance flag starts at Gentle', () {
      final safety = SafetyProfile.from(
        WizardAnswers(
          aboutYou: adult,
          health: const HealthSafety(doctorLimits: YesNoUnsure.yes),
        ),
        today,
      );
      expect(safety.startingIntensity(Intensity.pushHard), Intensity.gentle);
    });
  });
}
