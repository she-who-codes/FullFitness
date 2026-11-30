import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/choice_card.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 4, page 1 — plan length and start date (4.1, 4.2).
class PlanLengthPage extends ConsumerWidget {
  const PlanLengthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final controller = ref.read(wizardProvider.notifier);
    final today = ref.watch(clockProvider)();
    final schedule = answers.schedule;
    final length = answers.planLength;
    final recommended = PlanLength.recommendedFor(answers.mainGoal);
    final start = schedule.startOn(today);
    final end = schedule.endOn(today, length);
    final dates = MaterialLocalizations.of(context);

    Future<void> pickStart() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: start,
        firstDate: DateTime(today.year, today.month, today.day),
        lastDate: today.add(const Duration(days: 180)),
        helpText: 'Start date',
      );
      if (picked != null) {
        controller.updateSchedule((s) => s.copyWith(startDate: picked));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Plan & schedule',
          title: 'How long should your plan be?',
          supporting: 'Longer plans run in 3-week phases, each ending with a lighter '
              'week and a progress check.',
        ),
        const SizedBox(height: 20),
        for (final option in PlanLength.values) ...[
          ChoiceCard(
            label: option.label,
            badge: option == recommended ? 'Recommended' : null,
            subtitle: option.phases > 1 ? '${option.phases} phases' : 'One short block',
            selected: option == length,
            onTap: () => controller.updateSchedule((s) => s.copyWith(length: option)),
          ),
          const SizedBox(height: 8),
        ],
        Question(
          label: 'When do you want to start?',
          child: OutlinedButton.icon(
            icon: const Icon(Icons.event_outlined),
            label: Text(dates.formatFullDate(start)),
            onPressed: pickStart,
          ),
        ),
        NoticeCard(
          message: 'Your plan runs ${dates.formatMediumDate(start)} to '
              '${dates.formatMediumDate(end)}.',
        ),
      ],
    );
  }
}
