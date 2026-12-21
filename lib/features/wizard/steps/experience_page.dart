import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 6, page 1 — experience, current activity, styles enjoyed (6.1, 6.2, 6.4).
class ExperiencePage extends ConsumerWidget {
  const ExperiencePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(wizardProvider.select((s) => s.answers.workout));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Workout preferences',
          title: 'Tell us about your training',
          supporting: 'This sets where your plan starts, and what you actually want to show up for.',
        ),
        Question(
          label: 'How much training experience do you have?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final level in Experience.values) ...[
                ChoiceCard(
                  label: level.label,
                  subtitle: level.detail,
                  selected: workout.experience == level,
                  onTap: () => controller.updateWorkout((w) => w.copyWith(experience: level)),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        Question(
          label: 'How often do you work out right now?',
          child: SingleChoiceChips<CurrentFrequency>(
            options: CurrentFrequency.values,
            labelOf: (f) => f.label,
            selected: workout.frequency,
            onSelected: (f) => controller.updateWorkout((w) => w.copyWith(frequency: f)),
          ),
        ),
        Question(
          label: 'Which workout styles do you enjoy?',
          help: 'Pick all that apply. Your plan leans on these.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final style in WorkoutStyle.values)
                FilterChip(
                  label: Text(style.label),
                  selected: workout.enjoy.contains(style),
                  onSelected: (on) => controller.updateWorkout((w) => w.toggleEnjoy(style, on)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
