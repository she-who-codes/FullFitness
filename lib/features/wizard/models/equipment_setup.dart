import 'package:flutter/foundation.dart';

const Object _unset = Object();

/// Design doc 5.1.
enum TrainingPlace {
  home('Home'),
  gym('Commercial gym'),
  outdoors('Outdoors'),
  travel('Hotel or travel'),
  workGym('Work gym');

  const TrainingPlace(this.label);
  final String label;
}

/// Design doc 5.2 — pre-fills the equipment list.
enum GearPreset {
  fullGym('Full gym', 'Everything a typical gym has'),
  someGear('Home with some gear', 'Pick what you have on the next screen'),
  bodyweight('No equipment', 'Bodyweight only');

  const GearPreset(this.label, this.description);
  final String label;
  final String description;

  Set<Gear> get gear => switch (this) {
        GearPreset.fullGym => Gear.values.toSet(),
        GearPreset.someGear => {Gear.dumbbells, Gear.bands, Gear.yogaMat},
        GearPreset.bodyweight => <Gear>{},
      };
}

enum GearGroup {
  freeWeights('Free weights'),
  stations('Stations'),
  cardio('Cardio'),
  accessories('Accessories');

  const GearGroup(this.label);
  final String label;
}

/// Design doc 5.3.
enum Gear {
  dumbbells('Dumbbells', GearGroup.freeWeights),
  adjustableDumbbells('Adjustable dumbbells', GearGroup.freeWeights),
  kettlebells('Kettlebells', GearGroup.freeWeights),
  barbell('Barbell and plates', GearGroup.freeWeights),
  ezBar('EZ bar', GearGroup.freeWeights),
  squatRack('Squat rack', GearGroup.stations),
  bench('Bench', GearGroup.stations),
  pullUpBar('Pull-up bar', GearGroup.stations),
  cableMachine('Cable machine', GearGroup.stations),
  weightMachines('Weight machines', GearGroup.stations),
  smithMachine('Smith machine', GearGroup.stations),
  treadmill('Treadmill', GearGroup.cardio),
  bike('Bike', GearGroup.cardio),
  rower('Rower', GearGroup.cardio),
  elliptical('Elliptical', GearGroup.cardio),
  stairClimber('Stair climber', GearGroup.cardio),
  jumpRope('Jump rope', GearGroup.cardio),
  bands('Resistance bands', GearGroup.accessories),
  suspension('Suspension trainer', GearGroup.accessories),
  yogaMat('Yoga mat', GearGroup.accessories),
  foamRoller('Foam roller', GearGroup.accessories),
  stabilityBall('Stability ball', GearGroup.accessories),
  medicineBall('Medicine ball', GearGroup.accessories),
  plyoBox('Plyo box', GearGroup.accessories),
  sled('Sled', GearGroup.accessories);

  const Gear(this.label, this.group);
  final String label;
  final GearGroup group;

  static List<Gear> inGroup(GearGroup group) =>
      values.where((g) => g.group == group).toList();
}

/// Design doc 5.4.
enum SpaceSize {
  small('Small', 'No room to jump or lunge far'),
  medium('Medium', null),
  large('Large or outdoors', null);

  const SpaceSize(this.label, this.note);
  final String label;
  final String? note;
}

/// Step 5 answers.
@immutable
class EquipmentSetup {
  const EquipmentSetup({
    this.places = const {},
    this.preset,
    this.gear = const {},
    this.heaviestDumbbellKg,
    this.space,
    this.quiet = false,
    this.hasWatch,
    this.watchBrand = '',
  });

  final Set<TrainingPlace> places;
  final GearPreset? preset;
  final Set<Gear> gear;

  /// Heaviest adjustable dumbbell, stored in kg.
  final double? heaviestDumbbellKg;
  final SpaceSize? space;

  /// No jumping or dropping weights.
  final bool quiet;
  final bool? hasWatch;
  final String watchBrand;

  bool get bodyweightOnly => gear.isEmpty;

  /// False when the space is small or workouts must be quiet; the plan then
  /// leaves out jumps and other high-impact moves.
  bool get allowsJumping => !quiet && space != SpaceSize.small;

  EquipmentSetup copyWith({
    Set<TrainingPlace>? places,
    Object? preset = _unset,
    Set<Gear>? gear,
    Object? heaviestDumbbellKg = _unset,
    Object? space = _unset,
    bool? quiet,
    Object? hasWatch = _unset,
    String? watchBrand,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return EquipmentSetup(
      places: places ?? this.places,
      preset: pick(preset, this.preset),
      gear: gear ?? this.gear,
      heaviestDumbbellKg: pick(heaviestDumbbellKg, this.heaviestDumbbellKg),
      space: pick(space, this.space),
      quiet: quiet ?? this.quiet,
      hasWatch: pick(hasWatch, this.hasWatch),
      watchBrand: watchBrand ?? this.watchBrand,
    );
  }
}
