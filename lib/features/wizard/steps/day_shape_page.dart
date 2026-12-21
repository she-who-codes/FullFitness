import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/time_button.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 8, page 1 — wake and bed times, weekends, meals, snacks, fixed
/// meal times (8.1, 8.2, 8.6, 8.7, 8.9).
class DayShapePage extends ConsumerStatefulWidget {
  const DayShapePage({super.key});

  @override
  ConsumerState<DayShapePage> createState() => _DayShapePageState();
}

class _DayShapePageState extends ConsumerState<DayShapePage> {
  final _fixedName = TextEditingController();
  TimeOfDay? _fixedTime;

  @override
  void dispose() {
    _fixedName.dispose();
    super.dispose();
  }

  void _addFixedMeal() {
    final name = _fixedName.text.trim();
    final time = _fixedTime;
    if (name.isEmpty || time == null) return;
    ref.read(wizardProvider.notifier).updateMealTiming(
          (m) => m.copyWith(fixedMeals: [...m.fixedMeals, FixedMeal(name, time)]),
        );
    _fixedName.clear();
    setState(() => _fixedTime = null);
  }

  @override
  Widget build(BuildContext context) {
    final timing = ref.watch(wizardProvider.select((s) => s.answers.mealTiming));
    final controller = ref.read(wizardProvider.notifier);
    const morning = TimeOfDay(hour: 7, minute: 0);
    const night = TimeOfDay(hour: 22, minute: 30);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Fasting & meal times',
          title: 'What does your day look like?',
          supporting: 'Your meals and check-ins are timed around this.',
        ),
        Question(
          label: 'When do you usually wake up and go to bed?',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              TimeButton(
                label: 'Wake',
                value: timing.wake,
                initial: morning,
                onChanged: (t) => controller.updateMealTiming((m) => m.copyWith(wake: t)),
              ),
              TimeButton(
                label: 'Bed',
                value: timing.bed,
                initial: night,
                onChanged: (t) => controller.updateMealTiming((m) => m.copyWith(bed: t)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('My weekends are different'),
          value: timing.weekendDifferent,
          onChanged: (on) => controller.updateMealTiming((m) => m.copyWith(weekendDifferent: on)),
        ),
        if (timing.weekendDifferent)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              TimeButton(
                label: 'Weekend wake',
                value: timing.weekendWake,
                initial: timing.wake ?? morning,
                onChanged: (t) => controller.updateMealTiming((m) => m.copyWith(weekendWake: t)),
              ),
              TimeButton(
                label: 'Weekend bed',
                value: timing.weekendBed,
                initial: timing.bed ?? night,
                onChanged: (t) => controller.updateMealTiming((m) => m.copyWith(weekendBed: t)),
              ),
            ],
          ),
        Question(
          label: 'How many meals a day?',
          child: SingleChoiceChips<int>(
            options: const [2, 3, 4, 5],
            labelOf: (n) => n == 5 ? '5+' : '$n',
            selected: timing.mealsPerDay,
            onSelected: (n) => controller.updateMealTiming((m) => m.copyWith(mealsPerDay: n)),
          ),
        ),
        Question(
          label: 'How many snacks?',
          child: SingleChoiceChips<int>(
            options: const [0, 1, 2, 3],
            labelOf: (n) => '$n',
            selected: timing.snacks,
            onSelected: (n) => controller.updateMealTiming((m) => m.copyWith(snacks: n)),
          ),
        ),
        Question(
          label: 'Any meals at a fixed time?',
          optional: true,
          help: 'For example family dinner at 6, or a set lunch break. We keep these in place.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final meal in timing.fixedMeals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restaurant_outlined),
                  title: Text(meal.name),
                  subtitle: Text(meal.time.format(context)),
                  trailing: IconButton(
                    tooltip: 'Remove ${meal.name}',
                    icon: const Icon(Icons.close),
                    onPressed: () => controller.updateMealTiming(
                      (m) => m.copyWith(fixedMeals: [...m.fixedMeals]..remove(meal)),
                    ),
                  ),
                ),
              TextField(
                controller: _fixedName,
                decoration: const InputDecoration(
                  labelText: 'Meal name',
                  hintText: 'e.g. Family dinner',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TimeButton(
                    label: 'Time',
                    value: _fixedTime,
                    initial: const TimeOfDay(hour: 18, minute: 0),
                    onChanged: (t) => setState(() => _fixedTime = t),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: _addFixedMeal,
                    child: const Text('Add'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
