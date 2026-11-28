import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../meals/comfort_level.dart';
import '../widgets/choice_card.dart';
import '../widgets/step_header.dart';
import '../wizard_controller.dart';

/// Step 7.7 — "Which of these would you happily make?"
class KitchenComfortStep extends ConsumerWidget {
  const KitchenComfortStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final controller = ref.read(wizardProvider.notifier);
    final picked = answers.comfortExampleIds;
    final level = answers.comfortLevel;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    void toggle(String id) {
      final next = {...picked};
      next.contains(id) ? next.remove(id) : next.add(id);
      controller.update((a) => a.copyWith(comfortExampleIds: next));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food · your kitchen',
          title: 'Which of these would you happily make?',
          supporting: 'Pick every one. Your meals will never be harder than these.',
        ),
        const SizedBox(height: 16),
        for (final example in comfortExamples) ...[
          ChoiceCard(
            label: example.name,
            subtitle: example.summary,
            multiSelect: true,
            selected: picked.contains(example.id),
            onTap: () => toggle(example.id),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your level: ${level.label}',
                  style: text.titleSmall?.copyWith(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 2),
                Text(
                  level.description,
                  style: text.bodySmall?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
