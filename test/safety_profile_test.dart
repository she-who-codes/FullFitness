import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/safety/safety_profile.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

final today = DateTime(2026, 11, 30);

WizardAnswers answers({DateTime? born, HealthSafety health = const HealthSafety()}) =>
    WizardAnswers(aboutYou: AboutYou(birthDate: born), health: health);

SafetyProfile profile({DateTime? born, HealthSafety health = const HealthSafety()}) =>
    SafetyProfile.from(answers(born: born, health: health), today);

void main() {
  group('age', () {
    test('counts the birthday correctly', () {
      expect(AboutYou(birthDate: DateTime(2000, 11, 30)).ageOn(today), 26);
      expect(AboutYou(birthDate: DateTime(2000, 12, 1)).ageOn(today), 25);
    });

    test('under 12 is blocked', () {
      final p = profile(born: DateTime(2015, 6, 1));
      expect(p.tooYoung, isTrue);
    });

    test('12 to 17 needs a parent and gets no deficit or fasting', () {
      final p = profile(born: DateTime(2011, 1, 1));
      expect(p.tooYoung, isFalse);
      expect(p.needsParentConsent, isTrue);
      expect(p.allowCalorieDeficit, isFalse);
      expect(p.allowFasting, isFalse);
    });

    test('adults can have a deficit and fasting', () {
      final p = profile(born: DateTime(1990, 1, 1));
      expect(p.needsParentConsent, isFalse);
      expect(p.allowCalorieDeficit, isTrue);
      expect(p.allowFasting, isTrue);
    });

    test('65 and over is an older adult', () {
      expect(profile(born: DateTime(1960, 1, 1)).olderAdult, isTrue);
    });
  });

  group('health', () {
    final adult = DateTime(1990, 1, 1);

    test('no answers means no clearance needed', () {
      expect(profile(born: adult).needsClearance, isFalse);
    });

    test('"Not sure" about doctor limits needs clearance', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(doctorLimits: YesNoUnsure.notSure),
      );
      expect(p.needsClearance, isTrue);
    });

    test('diabetes needs clearance and flags fasting', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(conditions: {Condition.diabetes}),
      );
      expect(p.needsClearance, isTrue);
      expect(p.fastingCaution, isTrue);
    });

    test('breastfeeding: no deficit, no fasting, pregnancy-safe exercises', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(pregnancy: PregnancyStatus.breastfeeding),
      );
      expect(p.allowCalorieDeficit, isFalse);
      expect(p.allowFasting, isFalse);
      expect(p.pregnancySafeOnly, isTrue);
      expect(p.needsClearance, isTrue);
    });

    test('"Prefer not to say" on pregnancy is treated cautiously', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(pregnancy: PregnancyStatus.preferNot),
      );
      expect(p.allowCalorieDeficit, isFalse);
      expect(p.allowFasting, isFalse);
      expect(p.pregnancySafeOnly, isTrue);
    });

    test('"None of these" on pregnancy changes nothing', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(pregnancy: PregnancyStatus.none),
      );
      expect(p.allowCalorieDeficit, isTrue);
      expect(p.pregnancySafeOnly, isFalse);
    });

    test('"Prefer not to say" on eating history turns on Gentle mode', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(eatingHistory: YesNoPrefer.preferNot),
      );
      expect(p.gentleMode, isTrue);
      expect(p.allowFasting, isFalse);
    });

    test('medication flags heart rate and fasting', () {
      final p = profile(
        born: adult,
        health: const HealthSafety(medication: YesNoUnsure.yes),
      );
      expect(p.heartRateCaution, isTrue);
      expect(p.fastingCaution, isTrue);
    });
  });

  group('Convert', () {
    test('5 ft 9 in round-trips', () {
      final cm = Convert.feetInchesToCm(5, 9);
      expect(cm, closeTo(175.26, 0.01));
      expect(Convert.cmToFeetInches(cm), (5, 9));
    });

    test('pounds to kilograms', () {
      expect(Convert.poundsToKg(182), closeTo(82.55, 0.01));
    });
  });
}
