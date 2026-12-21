import 'package:flutter/foundation.dart';

import '../../meals/comfort_level.dart';
import 'plan_schedule.dart' show Weekday;

const Object _unset = Object();

/// Design doc 7.1.
enum DietStyle {
  noPreference('No preference'),
  mediterranean('Mediterranean'),
  highProtein('High protein'),
  vegetarian('Vegetarian'),
  vegan('Vegan'),
  pescatarian('Pescatarian'),
  lowCarb('Low carb / keto'),
  paleo('Paleo'),
  other('Other');

  const DietStyle(this.label);
  final String label;
}

/// Design doc 7.2.
enum FoodRule {
  halal('Halal'),
  kosher('Kosher'),
  noPork('No pork'),
  noBeef('No beef'),
  seasonalFasts('Seasonal fasts (e.g. Ramadan, Lent)');

  const FoodRule(this.label);
  final String label;
}

/// Design doc 7.3. [term] is matched against a meal's "Contains" text.
enum Allergen {
  peanuts('Peanuts', 'peanut'),
  treeNuts('Tree nuts', 'nut'),
  dairy('Dairy or lactose', 'dairy'),
  eggs('Eggs', 'egg'),
  gluten('Gluten or wheat', 'gluten'),
  soy('Soy', 'soy'),
  fish('Fish', 'fish'),
  shellfish('Shellfish', 'shellfish'),
  sesame('Sesame', 'sesame');

  const Allergen(this.label, this.term);
  final String label;

  /// Lower-case word looked for in a meal's allergen text. "nut" also catches
  /// "peanuts" and "may contain nuts", which errs on the safe side.
  final String term;
}

/// Design doc 7.6.
enum Cuisine {
  american('American'),
  mexican('Mexican'),
  italian('Italian'),
  chinese('Chinese'),
  japanese('Japanese'),
  thai('Thai'),
  indian('Indian'),
  mediterranean('Mediterranean'),
  middleEastern('Middle Eastern'),
  southern('Southern / soul'),
  caribbean('Caribbean'),
  korean('Korean');

  const Cuisine(this.label);
  final String label;
}

/// Design doc 7.8.
enum KitchenTool {
  microwave('Microwave'),
  stovetop('Stovetop'),
  oven('Oven'),
  airFryer('Air fryer'),
  toaster('Toaster'),
  blender('Blender'),
  shakerBottle('Shaker bottle'),
  slowCooker('Slow cooker'),
  riceCooker('Rice cooker');

  const KitchenTool(this.label);
  final String label;
}

/// Design doc 7.9. Null [max] means no limit.
enum StepCap {
  upTo2('1–2', 2),
  upTo3('Up to 3', 3),
  upTo5('Up to 5', 5),
  any('Any', null);

  const StepCap(this.label, this.max);
  final String label;
  final int? max;

  static StepCap forLevel(ComfortLevel level) => switch (level) {
        ComfortLevel.grabAndGo => upTo2,
        ComfortLevel.keepItSimple => upTo3,
        ComfortLevel.comfortable => upTo5,
        ComfortLevel.confident => any,
      };
}

/// Design doc 7.10. Null [max] means no limit.
enum TimeCap {
  min5('5 min', 5),
  min10('10 min', 10),
  min20('20 min', 20),
  any('30+ min', null);

  const TimeCap(this.label, this.max);
  final String label;
  final int? max;

  static TimeCap forLevel(ComfortLevel level) => switch (level) {
        ComfortLevel.grabAndGo => min5,
        ComfortLevel.keepItSimple => min10,
        ComfortLevel.comfortable => min20,
        ComfortLevel.confident => any,
      };
}

/// Design doc 7.11.
enum Shortcut {
  rotisserieChicken('Rotisserie chicken'),
  microwaveRice('Microwave rice'),
  baggedSalad('Bagged salad'),
  frozenVeggies('Frozen veggies'),
  cannedTunaBeans('Canned tuna or beans'),
  precookedEggs('Pre-cooked eggs');

  const Shortcut(this.label);
  final String label;
}

/// Design doc 7.12.
enum MealPrep {
  oneDay('Yes, one prep day'),
  twoDays('Yes, two prep days'),
  none('No, cook as I go');

  const MealPrep(this.label);
  final String label;
}

/// Design doc 7.13.
enum CookingFor {
  justMe('Just me'),
  partner('Me and a partner'),
  family('Family');

  const CookingFor(this.label);
  final String label;
}

/// Design doc 7.14.
enum Budget {
  tight('Tight'),
  moderate('Moderate'),
  flexible('Flexible');

  const Budget(this.label);
  final String label;
}

/// Design doc 7.15.
enum EatingOut {
  rarely('Rarely'),
  oneToTwo('1–2× a week'),
  threeToFive('3–5× a week'),
  mostDays('Most days');

  const EatingOut(this.label);
  final String label;
}

/// Design doc 7.16.
enum DrinkType {
  coffeeTea('Coffee or tea'),
  sodaJuice('Soda or juice'),
  energy('Energy drinks'),
  alcohol('Alcohol');

  const DrinkType(this.label);
  final String label;
}

/// Design doc 7.17.
enum Tracking {
  caloriesMacros('Calories and macros', true),
  proteinOnly('Protein only', true),
  handPortions('Hand-size portions (no counting)', false),
  followMeals('No tracking, just follow the meals', false);

  const Tracking(this.label, this.usesNumbers);
  final String label;

  /// Number-based options are hidden in Gentle mode.
  final bool usesNumbers;
}

/// Design doc 7.18a.
enum ShakeFrequency {
  daily('Daily'),
  someDays('Some days'),
  none('No thanks');

  const ShakeFrequency(this.label);
  final String label;
}

/// Design doc 7.18b.
enum ShakeBase {
  water('Water', null),
  shelfMilk('Shelf-stable milk', Allergen.dairy),
  plantMilk('Oat or almond milk', Allergen.treeNuts);

  const ShakeBase(this.label, this.allergen);
  final String label;

  /// Hidden when the person is allergic to this. Oat milk is nut-free, but
  /// the option is labeled together with almond milk, so it hides with it.
  final Allergen? allergen;
}

/// Design doc 7.18c.
enum ShakeFlavor {
  chocolate('Chocolate', null),
  peanutButter('Peanut butter', Allergen.peanuts),
  vanilla('Vanilla', null),
  strawberry('Strawberry', null),
  coffee('Coffee', null);

  const ShakeFlavor(this.label, this.allergen);
  final String label;
  final Allergen? allergen;
}

/// Design doc 7.19.
enum Supplement {
  creatine('Creatine'),
  multivitamin('Multivitamin'),
  fishOil('Fish oil');

  const Supplement(this.label);
  final String label;
}

/// Step 7 answers (7.7, the kitchen comfort picks, live on WizardAnswers).
@immutable
class FoodPrefs {
  const FoodPrefs({
    this.dietStyle,
    this.dietOther = '',
    this.rules = const {},
    this.noRules = false,
    this.allergies = const {},
    this.allergyOther = '',
    this.noAllergies = false,
    this.wontEat = const [],
    this.love = const [],
    this.cuisines = const {},
    this.tools = const {},
    this.stepCap,
    this.timeCap,
    this.shortcuts = const {},
    this.mealPrep,
    this.prepDays = const {},
    this.cookingFor,
    this.familySize,
    this.budget,
    this.eatingOut,
    this.waterGlasses,
    this.drinks = const {},
    this.alcoholPerWeek,
    this.tracking,
    this.shakes,
    this.shakeBases = const {},
    this.shakeFlavors = const {},
    this.supplements = const {},
    this.noSupplements = false,
  });

  final DietStyle? dietStyle;
  final String dietOther;
  final Set<FoodRule> rules;
  final bool noRules;
  final Set<Allergen> allergies;
  final String allergyOther;
  final bool noAllergies;
  final List<String> wontEat;
  final List<String> love;
  final Set<Cuisine> cuisines;
  final Set<KitchenTool> tools;

  /// Null until changed; then [effectiveStepCap] follows the comfort level.
  final StepCap? stepCap;
  final TimeCap? timeCap;
  final Set<Shortcut> shortcuts;
  final MealPrep? mealPrep;
  final Set<Weekday> prepDays;
  final CookingFor? cookingFor;
  final int? familySize;
  final Budget? budget;
  final EatingOut? eatingOut;
  final int? waterGlasses;
  final Set<DrinkType> drinks;
  final int? alcoholPerWeek;
  final Tracking? tracking;
  final ShakeFrequency? shakes;
  final Set<ShakeBase> shakeBases;
  final Set<ShakeFlavor> shakeFlavors;
  final Set<Supplement> supplements;
  final bool noSupplements;

  StepCap effectiveStepCap(ComfortLevel level) => stepCap ?? StepCap.forLevel(level);
  TimeCap effectiveTimeCap(ComfortLevel level) => timeCap ?? TimeCap.forLevel(level);

  /// Gentle mode never shows number-based tracking, even if it was picked
  /// before Gentle mode turned on.
  Tracking? effectiveTracking({required bool gentleMode}) =>
      gentleMode && (tracking?.usesNumbers ?? false) ? Tracking.followMeals : tracking;

  bool get wantsShakes => shakes == ShakeFrequency.daily || shakes == ShakeFrequency.someDays;

  /// Allergen words to filter meals by.
  Set<String> get allergenTerms => {
        for (final a in allergies) a.term,
        if (allergyOther.isNotEmpty) allergyOther.toLowerCase(),
      };

  FoodPrefs copyWith({
    Object? dietStyle = _unset,
    String? dietOther,
    Set<FoodRule>? rules,
    bool? noRules,
    Set<Allergen>? allergies,
    String? allergyOther,
    bool? noAllergies,
    List<String>? wontEat,
    List<String>? love,
    Set<Cuisine>? cuisines,
    Set<KitchenTool>? tools,
    Object? stepCap = _unset,
    Object? timeCap = _unset,
    Set<Shortcut>? shortcuts,
    Object? mealPrep = _unset,
    Set<Weekday>? prepDays,
    Object? cookingFor = _unset,
    Object? familySize = _unset,
    Object? budget = _unset,
    Object? eatingOut = _unset,
    Object? waterGlasses = _unset,
    Set<DrinkType>? drinks,
    Object? alcoholPerWeek = _unset,
    Object? tracking = _unset,
    Object? shakes = _unset,
    Set<ShakeBase>? shakeBases,
    Set<ShakeFlavor>? shakeFlavors,
    Set<Supplement>? supplements,
    bool? noSupplements,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return FoodPrefs(
      dietStyle: pick(dietStyle, this.dietStyle),
      dietOther: dietOther ?? this.dietOther,
      rules: rules ?? this.rules,
      noRules: noRules ?? this.noRules,
      allergies: allergies ?? this.allergies,
      allergyOther: allergyOther ?? this.allergyOther,
      noAllergies: noAllergies ?? this.noAllergies,
      wontEat: wontEat ?? this.wontEat,
      love: love ?? this.love,
      cuisines: cuisines ?? this.cuisines,
      tools: tools ?? this.tools,
      stepCap: pick(stepCap, this.stepCap),
      timeCap: pick(timeCap, this.timeCap),
      shortcuts: shortcuts ?? this.shortcuts,
      mealPrep: pick(mealPrep, this.mealPrep),
      prepDays: prepDays ?? this.prepDays,
      cookingFor: pick(cookingFor, this.cookingFor),
      familySize: pick(familySize, this.familySize),
      budget: pick(budget, this.budget),
      eatingOut: pick(eatingOut, this.eatingOut),
      waterGlasses: pick(waterGlasses, this.waterGlasses),
      drinks: drinks ?? this.drinks,
      alcoholPerWeek: pick(alcoholPerWeek, this.alcoholPerWeek),
      tracking: pick(tracking, this.tracking),
      shakes: pick(shakes, this.shakes),
      shakeBases: shakeBases ?? this.shakeBases,
      shakeFlavors: shakeFlavors ?? this.shakeFlavors,
      supplements: supplements ?? this.supplements,
      noSupplements: noSupplements ?? this.noSupplements,
    );
  }
}
