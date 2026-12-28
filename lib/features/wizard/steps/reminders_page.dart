import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/time_button.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 11, page 3 — reminders and quiet hours, missed days, weekly
/// review day, accountability partner (11.7–11.10).
class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  late final TextEditingController _partner = TextEditingController(
    text: ref.read(wizardProvider).answers.coaching.partnerContact,
  );

  @override
  void dispose() {
    _partner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final coaching = answers.coaching;
    final controller = ref.read(wizardProvider.notifier);
    // Quiet hours default to bedtime through wake-up from Step 8.
    final quietStart = coaching.quietStart ?? answers.mealTiming.bed ?? const TimeOfDay(hour: 22, minute: 0);
    final quietEnd = coaching.quietEnd ?? answers.mealTiming.wake ?? const TimeOfDay(hour: 7, minute: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Motivation & check-ins',
          title: 'Reminders and support',
        ),
        Question(
          label: 'How many reminders?',
          child: SingleChoiceChips<ReminderLevel>(
            options: ReminderLevel.values,
            labelOf: (r) => r.label,
            selected: coaching.reminders,
            onSelected: (r) => controller.updateCoaching((c) => c.copyWith(reminders: r)),
          ),
        ),
        Question(
          label: 'Quiet hours',
          help: 'No reminders between these times.',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              TimeButton(
                label: 'From',
                value: quietStart,
                initial: quietStart,
                onChanged: (t) => controller.updateCoaching((c) => c.copyWith(quietStart: t)),
              ),
              TimeButton(
                label: 'Until',
                value: quietEnd,
                initial: quietEnd,
                onChanged: (t) => controller.updateCoaching((c) => c.copyWith(quietEnd: t)),
              ),
            ],
          ),
        ),
        Question(
          label: 'When you miss a day, what helps most?',
          child: SingleChoiceChips<MissedDayHelp>(
            options: MissedDayHelp.values,
            labelOf: (m) => m.label,
            selected: coaching.missedDay,
            onSelected: (m) => controller.updateCoaching((c) => c.copyWith(missedDay: m)),
          ),
        ),
        Question(
          label: 'Weekly review day',
          help: 'A short summary of your week and a look at the next one.',
          child: SingleChoiceChips<Weekday>(
            options: Weekday.values,
            labelOf: (d) => d.label,
            selected: coaching.effectiveReviewDay,
            onSelected: (d) => controller.updateCoaching((c) => c.copyWith(reviewDay: d)),
          ),
        ),
        Question(
          label: 'Invite an accountability partner?',
          optional: true,
          help: 'They see your weekly workouts and streaks. Never your weight, meals or '
              'health answers.',
          child: TextField(
            controller: _partner,
            enabled: !coaching.skipPartner,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Their email or phone number',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => controller.updateCoaching((c) => c.copyWith(partnerContact: v.trim())),
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Skip for now'),
          value: coaching.skipPartner,
          onChanged: (on) => controller.updateCoaching((c) => c.copyWith(skipPartner: on ?? false)),
        ),
        if (!coaching.skipPartner && coaching.partnerContact.isNotEmpty)
          const NoticeCard(
            message: "We'll send the invite once you finish setup. Nothing is sent until then.",
          ),
      ],
    );
  }
}
