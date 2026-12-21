import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 7, page 4 — kitchen tools, step and time limits, shortcuts
/// (7.8–7.11). The limits start at the kitchen comfort level (7.7).
class KitchenLimitsPage extends ConsumerWidget {
  const KitchenLimitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final food = answers.food;
    final level = answers.comfortLevel;
    final controller = ref.read(wizardProvider.notifier);

    Widget segmented<T>(List<T> options, String Function(T) label, T selected, ValueChanged<T> onPick) {
      return SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [for (final o in options) ButtonSegment<T>(value: o, label: Text(label(o)))],
        selected: {selected},
        onSelectionChanged: (v) => onPick(v.first),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Food · your kitchen',
          title: 'What can you cook with?',
          supporting: 'Every ingredient comes from a regular grocery store. No specialty shops.',
        ),
        Question(
          label: 'Kitchen tools you have',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tool in KitchenTool.values)
                FilterChip(
                  label: Text(tool.label),
                  selected: food.tools.contains(tool),
                  onSelected: (on) =>
                      controller.updateFood((f) => f.copyWith(tools: toggled(f.tools, tool, on))),
                ),
            ],
          ),
        ),
        Question(
          label: "Most steps you'll do for one meal",
          help: 'Set from your answer on the last page. Change it if you like.',
          child: segmented<StepCap>(
            StepCap.values,
            (c) => c.label,
            food.effectiveStepCap(level),
            (c) => controller.updateFood((f) => f.copyWith(stepCap: c)),
          ),
        ),
        Question(
          label: "Longest you'll spend on one meal",
          child: segmented<TimeCap>(
            TimeCap.values,
            (c) => c.label,
            food.effectiveTimeCap(level),
            (c) => controller.updateFood((f) => f.copyWith(timeCap: c)),
          ),
        ),
        Question(
          label: "Shortcuts you're happy to use",
          help: 'Store-bought shortcuts swap out cooking steps.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final shortcut in Shortcut.values)
                FilterChip(
                  label: Text(shortcut.label),
                  selected: food.shortcuts.contains(shortcut),
                  onSelected: (on) => controller.updateFood(
                    (f) => f.copyWith(shortcuts: toggled(f.shortcuts, shortcut, on)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
