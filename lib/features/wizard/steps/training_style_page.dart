import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 6, page 3 — avoid list, split, variety, intensity, explanations
/// (6.5–6.9).
class TrainingStylePage extends ConsumerWidget {
  const TrainingStylePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final workout = answers.workout;
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final starts = safety.startingIntensity(workout.intensity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Workout preferences',
          title: 'How do you like to train?',
        ),
        Question(
          label: "Anything you'd rather avoid?",
          help: "We'll leave these out of your plan.",
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final extra in AvoidExtra.values)
                FilterChip(
                  label: Text(extra.label),
                  selected: workout.avoidExtras.contains(extra),
                  onSelected: (on) => controller.updateWorkout((w) {
                    final next = {...w.avoidExtras};
                    on ? next.add(extra) : next.remove(extra);
                    return w.copyWith(avoidExtras: next, noAvoid: false);
                  }),
                ),
              for (final style in WorkoutStyle.values)
                FilterChip(
                  label: Text(style.label),
                  selected: workout.avoidStyles.contains(style),
                  onSelected: (on) => controller.updateWorkout((w) => w.toggleAvoid(style, on)),
                ),
              FilterChip(
                label: const Text('Nothing to avoid'),
                selected: workout.noAvoid,
                onSelected: (on) => controller.updateWorkout(
                  (w) => w.copyWith(noAvoid: on, avoidStyles: {}, avoidExtras: {}),
                ),
              ),
            ],
          ),
        ),
        Question(
          label: 'How do you like your week split?',
          child: SingleChoiceChips<TrainingSplit>(
            options: TrainingSplit.values,
            labelOf: (o) => o.label,
            selected: workout.split,
            onSelected: (o) => controller.updateWorkout((w) => w.copyWith(split: o)),
          ),
        ),
        Question(
          label: 'Same routine or variety?',
          child: SingleChoiceChips<Variety>(
            options: Variety.values,
            labelOf: (o) => o.label,
            selected: workout.variety,
            onSelected: (o) => controller.updateWorkout((w) => w.copyWith(variety: o)),
          ),
        ),
        Question(
          label: 'How hard do you want it to feel?',
          child: SingleChoiceChips<Intensity>(
            options: Intensity.values,
            labelOf: (o) => o.label,
            selected: workout.intensity,
            onSelected: (o) => controller.updateWorkout((w) => w.copyWith(intensity: o)),
          ),
        ),
        if (workout.intensity != null && starts != workout.intensity)
          NoticeCard(
            tone: NoticeTone.caution,
            message: "Because of your health answers, you'll start at ${starts.label}. "
                'Once your doctor gives the okay, you can step it up in Settings.',
          ),
        Question(
          label: 'How do you want exercises explained?',
          help: 'Pick any.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final format in ExplainFormat.values)
                FilterChip(
                  label: Text(format.label),
                  selected: workout.explain.contains(format),
                  onSelected: (on) => controller.updateWorkout((w) {
                    final next = {...w.explain};
                    on ? next.add(format) : next.remove(format);
                    return w.copyWith(explain: next);
                  }),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
