import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 2, page 1 — disclaimer, doctor limits, conditions (2.1, 2.2).
class HealthScreeningPage extends ConsumerWidget {
  const HealthScreeningPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(wizardProvider.select((s) => s.answers.health));
    final controller = ref.read(wizardProvider.notifier);
    final screeningFlag = health.doctorLimits == YesNoUnsure.yes ||
        health.doctorLimits == YesNoUnsure.notSure ||
        health.conditions.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Health & safety',
          title: 'A few health questions',
          supporting: 'Your answers adjust your plan. They never lock you out, and they stay private.',
        ),
        const NoticeCard(
          title: "FullFitness isn't medical advice",
          message: 'It gives general fitness and food guidance. Check with your doctor '
              'before starting a new exercise or eating plan.',
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: health.acknowledgedDisclaimer,
          title: const Text('I understand'),
          onChanged: (value) => controller.updateHealth(
            (h) => h.copyWith(acknowledgedDisclaimer: value ?? false),
          ),
        ),
        Question(
          label: 'Has a doctor ever told you to limit physical activity?',
          child: SingleChoiceChips<YesNoUnsure>(
            options: YesNoUnsure.values,
            labelOf: (o) => o.label,
            selected: health.doctorLimits,
            onSelected: (o) => controller.updateHealth((h) => h.copyWith(doctorLimits: o)),
          ),
        ),
        Question(
          label: 'Do any of these apply to you?',
          help: 'Select all that apply.',
          child: MultiChoiceChips<Condition>(
            options: Condition.values,
            labelOf: (c) => c.label,
            selected: health.conditions,
            noneSelected: health.noConditions,
            noneLabel: 'None of these',
            onChanged: (set, none) => controller.updateHealth(
              (h) => h.copyWith(conditions: set, noConditions: none),
            ),
          ),
        ),
        if (screeningFlag)
          const NoticeCard(
            tone: NoticeTone.caution,
            message: "We'll start you at a lower intensity. Check with your doctor "
                'before you train harder.',
          ),
      ],
    );
  }
}
