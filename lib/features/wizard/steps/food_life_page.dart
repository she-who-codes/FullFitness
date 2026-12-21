import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 7, page 5 — meal prep, who you cook for, budget, eating out
/// (7.12–7.15).
class FoodLifePage extends ConsumerWidget {
  const FoodLifePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final food = ref.watch(wizardProvider.select((s) => s.answers.food));
    final controller = ref.read(wizardProvider.notifier);
    final maxPrepDays = food.mealPrep == MealPrep.oneDay ? 1 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food',
          title: 'How does food fit your week?',
        ),
        Question(
          label: 'Do you want to meal prep?',
          help: 'Cooking a batch ahead means less cooking on busy days.',
          child: SingleChoiceChips<MealPrep>(
            options: MealPrep.values,
            labelOf: (m) => m.label,
            selected: food.mealPrep,
            onSelected: (m) => controller.updateFood(
              (f) => f.copyWith(
                mealPrep: m,
                prepDays: m == MealPrep.none ? <Weekday>{} : f.prepDays.take(m == MealPrep.oneDay ? 1 : 2).toSet(),
              ),
            ),
          ),
        ),
        if (food.mealPrep != null && food.mealPrep != MealPrep.none)
          Question(
            label: maxPrepDays == 1 ? 'Which day?' : 'Which two days?',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in Weekday.values)
                  FilterChip(
                    label: Text(day.label),
                    selected: food.prepDays.contains(day),
                    onSelected: (on) => controller.updateFood((f) {
                      if (!on) return f.copyWith(prepDays: toggled(f.prepDays, day, false));
                      // Picking past the limit replaces the oldest pick.
                      final kept = f.prepDays.toList();
                      while (kept.length >= maxPrepDays) {
                        kept.removeAt(0);
                      }
                      return f.copyWith(prepDays: {...kept, day});
                    }),
                  ),
              ],
            ),
          ),
        Question(
          label: 'Who are you cooking for?',
          child: SingleChoiceChips<CookingFor>(
            options: CookingFor.values,
            labelOf: (c) => c.label,
            selected: food.cookingFor,
            onSelected: (c) => controller.updateFood((f) => f.copyWith(cookingFor: c)),
          ),
        ),
        if (food.cookingFor == CookingFor.family) ...[
          const SizedBox(height: 12),
          NumberField(
            label: 'How many people, including you?',
            value: food.familySize?.toDouble(),
            onChanged: (v) => controller.updateFood((f) => f.copyWith(familySize: v?.round())),
          ),
        ],
        Question(
          label: "What's your weekly food budget?",
          child: SingleChoiceChips<Budget>(
            options: Budget.values,
            labelOf: (b) => b.label,
            selected: food.budget,
            onSelected: (b) => controller.updateFood((f) => f.copyWith(budget: b)),
          ),
        ),
        Question(
          label: 'How often do you eat out or order in?',
          help: "We'll add simple ordering guides for the places you go.",
          child: SingleChoiceChips<EatingOut>(
            options: EatingOut.values,
            labelOf: (e) => e.label,
            selected: food.eatingOut,
            onSelected: (e) => controller.updateFood((f) => f.copyWith(eatingOut: e)),
          ),
        ),
      ],
    );
  }
}
