import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 1, page 3 — daily activity, sleep, stress (1.7–1.9).
class AboutYouDaysPage extends ConsumerWidget {
  const AboutYouDaysPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final about = ref.watch(wizardProvider.select((s) => s.answers.aboutYou));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'About you',
          title: 'What are your days like?',
          supporting: 'This shapes how hard your plan pushes and how much rest it builds in.',
        ),
        Question(
          label: 'How active are you outside of workouts?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final level in ActivityLevel.values) ...[
                ChoiceCard(
                  label: level.label,
                  subtitle: level.example,
                  selected: about.activity == level,
                  onTap: () => controller.updateAboutYou((a) => a.copyWith(activity: level)),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        Question(
          label: 'How much do you usually sleep?',
          child: SingleChoiceChips<SleepBand>(
            options: SleepBand.values,
            labelOf: (s) => s.label,
            selected: about.sleep,
            onSelected: (s) => controller.updateAboutYou((a) => a.copyWith(sleep: s)),
          ),
        ),
        Question(
          label: 'How stressed are you most days?',
          child: SingleChoiceChips<StressLevel>(
            options: StressLevel.values,
            labelOf: (s) => s.label,
            selected: about.stress,
            onSelected: (s) => controller.updateAboutYou((a) => a.copyWith(stress: s)),
          ),
        ),
      ],
    );
  }
}
