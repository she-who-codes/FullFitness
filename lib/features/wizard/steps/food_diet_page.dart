import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 7, page 1 — eating style, food rules, allergies (7.1–7.3).
class FoodDietPage extends ConsumerStatefulWidget {
  const FoodDietPage({super.key});

  @override
  ConsumerState<FoodDietPage> createState() => _FoodDietPageState();
}

class _FoodDietPageState extends ConsumerState<FoodDietPage> {
  late final TextEditingController _dietOther = TextEditingController(
    text: ref.read(wizardProvider).answers.food.dietOther,
  );
  late final TextEditingController _allergyOther = TextEditingController(
    text: ref.read(wizardProvider).answers.food.allergyOther,
  );

  @override
  void dispose() {
    _dietOther.dispose();
    _allergyOther.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final food = ref.watch(wizardProvider.select((s) => s.answers.food));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food',
          title: 'How do you eat?',
          supporting: 'Allergies are hard rules: no meal or shake will ever include them.',
        ),
        Question(
          label: 'Do you follow a style of eating?',
          child: SingleChoiceChips<DietStyle>(
            options: DietStyle.values,
            labelOf: (d) => d.label,
            selected: food.dietStyle,
            onSelected: (d) => controller.updateFood((f) => f.copyWith(dietStyle: d)),
          ),
        ),
        if (food.dietStyle == DietStyle.other) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _dietOther,
            decoration: const InputDecoration(
              labelText: 'Which one?',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => controller.updateFood((f) => f.copyWith(dietOther: v.trim())),
          ),
        ],
        Question(
          label: 'Any religious or cultural food rules?',
          child: MultiChoiceChips<FoodRule>(
            options: FoodRule.values,
            labelOf: (r) => r.label,
            selected: food.rules,
            noneSelected: food.noRules,
            onChanged: (set, none) =>
                controller.updateFood((f) => f.copyWith(rules: set, noRules: none)),
          ),
        ),
        if (food.rules.contains(FoodRule.seasonalFasts))
          const NoticeCard(
            message: "We'll ask about meal times next, and your plan can switch "
                'to your fasting schedule during those seasons.',
          ),
        Question(
          label: 'Any allergies or intolerances?',
          child: MultiChoiceChips<Allergen>(
            options: Allergen.values,
            labelOf: (a) => a.label,
            selected: food.allergies,
            noneSelected: food.noAllergies,
            onChanged: (set, none) =>
                controller.updateFood((f) => f.copyWith(allergies: set, noAllergies: none)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _allergyOther,
          decoration: const InputDecoration(
            labelText: 'Something else? (optional)',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => controller.updateFood((f) => f.copyWith(allergyOther: v.trim())),
        ),
      ],
    );
  }
}
