import 'package:flutter_test/flutter_test.dart';
import 'package:fullfitness/features/wizard/wizard_answers.dart';

void main() {
  group('GearPreset', () {
    test('full gym selects every item', () {
      expect(GearPreset.fullGym.gear, Gear.values.toSet());
    });

    test('no equipment selects nothing', () {
      expect(GearPreset.bodyweight.gear, isEmpty);
      expect(
        EquipmentSetup(gear: GearPreset.bodyweight.gear).bodyweightOnly,
        isTrue,
      );
    });

    test('some gear starts with dumbbells, bands and a mat', () {
      expect(
        GearPreset.someGear.gear,
        {Gear.dumbbells, Gear.bands, Gear.yogaMat},
      );
    });
  });

  test('every item belongs to exactly one group', () {
    final grouped = [for (final g in GearGroup.values) ...Gear.inGroup(g)];
    expect(grouped.length, Gear.values.length);
    expect(grouped.toSet(), Gear.values.toSet());
  });

  group('allowsJumping', () {
    test('default allows jumping', () {
      expect(const EquipmentSetup().allowsJumping, isTrue);
    });

    test('quiet workouts rule out jumping', () {
      expect(const EquipmentSetup(quiet: true).allowsJumping, isFalse);
    });

    test('a small space rules out jumping', () {
      expect(const EquipmentSetup(space: SpaceSize.small).allowsJumping, isFalse);
    });
  });

  test('clearing the dumbbell weight works', () {
    const setup = EquipmentSetup(heaviestDumbbellKg: 22.5);
    expect(setup.copyWith(heaviestDumbbellKg: null).heaviestDumbbellKg, isNull);
    expect(setup.copyWith(quiet: true).heaviestDumbbellKg, 22.5);
  });
}
