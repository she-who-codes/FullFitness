import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 7, page 6 — drinks, tracking, protein shakes, supplements
/// (7.16–7.19).
class DrinksShakesPage extends ConsumerWidget {
  const DrinksShakesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final food = answers.food;
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final allergies = food.allergies;
    final trackingOptions = Tracking.values
        .where((t) => !safety.gentleMode || !t.usesNumbers)
        .toList();
    final bases = ShakeBase.values.where((b) => !allergies.contains(b.allergen)).toList();
    final flavors = ShakeFlavor.values.where((f) => !allergies.contains(f.allergen)).toList();
    final drinkOptions = DrinkType.values
        .where((d) => d != DrinkType.alcohol || !safety.needsParentConsent)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food',
          title: 'Drinks, tracking and shakes',
        ),
        Question(
          label: 'About how many glasses of water a day?',
          child: NumberField(
            label: 'Glasses',
            value: food.waterGlasses?.toDouble(),
            onChanged: (v) => controller.updateFood((f) => f.copyWith(waterGlasses: v?.round())),
          ),
        ),
        Question(
          label: 'What else do you usually drink?',
          help: 'Pick any.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final drink in drinkOptions)
                FilterChip(
                  label: Text(drink.label),
                  selected: food.drinks.contains(drink),
                  onSelected: (on) =>
                      controller.updateFood((f) => f.copyWith(drinks: toggled(f.drinks, drink, on))),
                ),
            ],
          ),
        ),
        if (food.drinks.contains(DrinkType.alcohol) && !safety.needsParentConsent) ...[
          const SizedBox(height: 12),
          NumberField(
            label: 'Drinks per week',
            value: food.alcoholPerWeek?.toDouble(),
            onChanged: (v) => controller.updateFood((f) => f.copyWith(alcoholPerWeek: v?.round())),
          ),
        ],
        Question(
          label: 'How do you want to track food?',
          child: SingleChoiceChips<Tracking>(
            options: trackingOptions,
            labelOf: (t) => t.label,
            selected: food.effectiveTracking(gentleMode: safety.gentleMode),
            onSelected: (t) => controller.updateFood((f) => f.copyWith(tracking: t)),
          ),
        ),
        Question(
          label: 'Add protein shakes?',
          help: 'Pantry-only ingredients you can buy in bulk at Walmart or Amazon.',
          child: SingleChoiceChips<ShakeFrequency>(
            options: ShakeFrequency.values,
            labelOf: (s) => s.label,
            selected: food.shakes,
            onSelected: (s) => controller.updateFood((f) => f.copyWith(shakes: s)),
          ),
        ),
        if (food.wantsShakes) ...[
          Question(
            label: 'Mix it with',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final base in bases)
                  FilterChip(
                    label: Text(base.label),
                    selected: food.shakeBases.contains(base),
                    onSelected: (on) => controller.updateFood(
                      (f) => f.copyWith(shakeBases: toggled(f.shakeBases, base, on)),
                    ),
                  ),
              ],
            ),
          ),
          Question(
            label: 'Flavors you like',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final flavor in flavors)
                  FilterChip(
                    label: Text(flavor.label),
                    selected: food.shakeFlavors.contains(flavor),
                    onSelected: (on) => controller.updateFood(
                      (f) => f.copyWith(shakeFlavors: toggled(f.shakeFlavors, flavor, on)),
                    ),
                  ),
              ],
            ),
          ),
          if (allergies.contains(Allergen.dairy))
            const NoticeCard(
              message: 'Most protein powder is whey, which is dairy. Your shakes will use '
                  'a plant-based powder instead.',
            ),
        ],
        Question(
          label: 'Open to any other supplements?',
          child: MultiChoiceChips<Supplement>(
            options: Supplement.values,
            labelOf: (s) => s.label,
            selected: food.supplements,
            noneSelected: food.noSupplements,
            onChanged: (set, none) =>
                controller.updateFood((f) => f.copyWith(supplements: set, noSupplements: none)),
          ),
        ),
        if (food.supplements.isNotEmpty || food.wantsShakes)
          const NoticeCard(
            message: 'Check with your doctor or pharmacist before starting any supplement, '
                'protein powder included.',
          ),
      ],
    );
  }
}
