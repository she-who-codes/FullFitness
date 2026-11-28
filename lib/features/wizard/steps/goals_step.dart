import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/choice_card.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 3.1 — "What's your main goal?"
class GoalsStep extends ConsumerWidget {
  const GoalsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(wizardProvider.select((s) => s.answers.mainGoal));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Goals',
          title: "What's your main goal?",
          supporting: 'Pick one. You can add up to two more on the next screen.',
        ),
        const SizedBox(height: 20),
        for (final goal in MainGoal.values) ...[
          ChoiceCard(
            label: goal.label,
            selected: goal == selected,
            onTap: () => controller.update((a) => a.copyWith(mainGoal: goal)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
