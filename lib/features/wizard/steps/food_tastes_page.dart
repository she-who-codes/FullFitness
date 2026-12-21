import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/tag_input.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 7, page 2 — foods you won't eat, foods you love, cuisines (7.4–7.6).
class FoodTastesPage extends ConsumerWidget {
  const FoodTastesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final food = ref.watch(wizardProvider.select((s) => s.answers.food));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food',
          title: 'What do you like to eat?',
          supporting: 'Meals you enjoy are meals you stick with.',
        ),
        Question(
          label: "Foods you won't eat",
          optional: true,
          child: TagInput(
            label: 'Add a food',
            hint: 'e.g. mushrooms',
            tags: food.wontEat,
            onChanged: (tags) => controller.updateFood((f) => f.copyWith(wontEat: tags)),
          ),
        ),
        Question(
          label: 'Foods you love',
          optional: true,
          help: "We'll build these into your meals each week.",
          child: TagInput(
            label: 'Add a food',
            hint: 'e.g. tacos',
            tags: food.love,
            onChanged: (tags) => controller.updateFood((f) => f.copyWith(love: tags)),
          ),
        ),
        Question(
          label: 'Favorite cuisines',
          help: 'Pick any.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cuisine in Cuisine.values)
                FilterChip(
                  label: Text(cuisine.label),
                  selected: food.cuisines.contains(cuisine),
                  onSelected: (on) => controller.updateFood(
                    (f) => f.copyWith(cuisines: toggled(f.cuisines, cuisine, on)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
