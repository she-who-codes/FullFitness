import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/time_button.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 11, page 2 — when to check in, what it asks, weigh-ins
/// (11.4–11.6). Check-ins stay under 60 seconds.
class CheckInsPage extends ConsumerWidget {
  const CheckInsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final coaching = answers.coaching;
    final controller = ref.read(wizardProvider.notifier);
    final gentle = SafetyProfile.from(answers, ref.watch(clockProvider)()).gentleMode;
    final when = coaching.checkInWhen;
    final items = coaching.effectiveCheckInItems(gentleMode: gentle);
    final wake = answers.mealTiming.wake;
    final bed = answers.mealTiming.bed;

    // Defaults from Step 8: half an hour after waking, an hour before bed.
    final morningDefault = wake == null
        ? const TimeOfDay(hour: 7, minute: 30)
        : timeFromMinutes(minutesOf(wake) + 30);
    final eveningDefault = bed == null
        ? const TimeOfDay(hour: 20, minute: 30)
        : timeFromMinutes(minutesOf(bed) - 60);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Motivation & check-ins',
          title: 'Your daily check-in',
          supporting: 'Under 60 seconds, so it never feels like homework.',
        ),
        Question(
          label: 'When should we check in?',
          child: SingleChoiceChips<CheckInWhen>(
            options: CheckInWhen.values,
            labelOf: (w) => w.label,
            selected: when,
            onSelected: (w) => controller.updateCoaching((c) => c.copyWith(checkInWhen: w)),
          ),
        ),
        if (when != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (when.hasMorning)
                TimeButton(
                  label: 'Morning',
                  value: coaching.morningTime ?? morningDefault,
                  initial: morningDefault,
                  onChanged: (t) => controller.updateCoaching((c) => c.copyWith(morningTime: t)),
                ),
              if (when.hasEvening)
                TimeButton(
                  label: 'Evening',
                  value: coaching.eveningTime ?? eveningDefault,
                  initial: eveningDefault,
                  onChanged: (t) => controller.updateCoaching((c) => c.copyWith(eveningTime: t)),
                ),
            ],
          ),
        ],
        Question(
          label: 'What should the check-in ask about?',
          help: 'All on to start. Fewer means a faster check-in.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in CheckInItem.values
                  .where((i) => !gentle || i != CheckInItem.mealsOnPlan))
                FilterChip(
                  label: Text(item.label),
                  selected: items.contains(item),
                  onSelected: (on) => controller.updateCoaching(
                    (c) => c.copyWith(checkInItems: toggled(items, item, on)),
                  ),
                ),
            ],
          ),
        ),
        Question(
          label: 'How often do you want to weigh in?',
          help: gentle
              ? 'Off to start. Turn it on only if it helps you.'
              : 'Daily weigh-ins are shown as a weekly average, since weight swings day to day.',
          child: SingleChoiceChips<WeighIn>(
            options: WeighIn.values.where((w) => !gentle || w.gentleOk).toList(),
            labelOf: (w) => w.label,
            selected: coaching.effectiveWeighIn(gentleMode: gentle),
            onSelected: (w) => controller.updateCoaching((c) => c.copyWith(weighIn: w)),
          ),
        ),
      ],
    );
  }
}
