/// Kitchen comfort levels (design doc, Step 7.7–7.10).
enum ComfortLevel {
  grabAndGo(1, 'Grab & go', maxSteps: 2, maxMinutes: 5),
  keepItSimple(2, 'Keep it simple', maxSteps: 3, maxMinutes: 10),
  comfortable(3, 'Comfortable', maxSteps: 5, maxMinutes: 20),
  confident(4, 'Confident', maxSteps: null, maxMinutes: null);

  const ComfortLevel(
    this.rank,
    this.label, {
    required this.maxSteps,
    required this.maxMinutes,
  });

  final int rank;
  final String label;

  /// Null means no limit.
  final int? maxSteps;
  final int? maxMinutes;

  String get description {
    if (maxSteps == null || maxMinutes == null) {
      return 'Any number of steps, 30 minutes or more.';
    }
    return 'Meals with up to $maxSteps steps, about $maxMinutes minutes.';
  }

  /// The lowest level whose limits a meal fits inside.
  static ComfortLevel forMeal({required int steps, required int minutes}) {
    for (final level in values) {
      final stepsOk = level.maxSteps == null || steps <= level.maxSteps!;
      final minutesOk = level.maxMinutes == null || minutes <= level.maxMinutes!;
      if (stepsOk && minutesOk) return level;
    }
    return confident;
  }

  /// The hardest example meal a person picks sets their level.
  static ComfortLevel fromPicked(Iterable<ComfortExample> picked) {
    var level = grabAndGo;
    for (final example in picked) {
      final fit = forMeal(steps: example.steps, minutes: example.minutes);
      if (fit.rank > level.rank) level = fit;
    }
    return level;
  }
}

/// An example meal shown in "Which of these would you happily make?".
class ComfortExample {
  const ComfortExample({
    required this.id,
    required this.name,
    required this.steps,
    required this.tool,
    required this.minutes,
  });

  final String id;
  final String name;
  final int steps;
  final String tool;
  final int minutes;

  String get summary => '$steps steps · $tool · $minutes min';
}

const comfortExamples = <ComfortExample>[
  ComfortExample(
    id: 'potato',
    name: 'Microwave potato with butter',
    steps: 2,
    tool: 'microwave',
    minutes: 10,
  ),
  ComfortExample(
    id: 'wrap',
    name: 'Turkey and cheese wrap',
    steps: 2,
    tool: 'no cooking',
    minutes: 3,
  ),
  ComfortExample(
    id: 'eggs',
    name: 'Scrambled eggs',
    steps: 3,
    tool: 'one pan',
    minutes: 5,
  ),
  ComfortExample(
    id: 'sheet-pan',
    name: 'Sheet-pan chicken and veggies',
    steps: 4,
    tool: 'oven',
    minutes: 30,
  ),
  ComfortExample(
    id: 'stir-fry',
    name: 'Chicken stir-fry with rice',
    steps: 6,
    tool: 'two pans',
    minutes: 25,
  ),
  ComfortExample(
    id: 'mashed',
    name: 'Mashed potatoes from scratch',
    steps: 6,
    tool: 'pot and masher',
    minutes: 30,
  ),
];
