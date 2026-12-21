import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/time_button.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 8, page 2 — fasting (8.3–8.5), eating before workouts (8.8) and
/// the timing rule. Fasting only appears when the safety profile allows it.
class FastingPage extends ConsumerWidget {
  const FastingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final timing = answers.mealTiming;
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final workoutBand = answers.schedule.workoutTime;
    final exact = answers.schedule.workoutClock;
    final outside =
        safety.allowFasting ? timing.workoutOutsideWindow(workoutBand, exact: exact) : null;
    final suggestedStart = timing.windowStartForWorkout(workoutBand, exact: exact);
    final minutes = timing.windowMinutes;
    final windowLength = minutes == null
        ? null
        : (minutes % 60 == 0
            ? '${minutes ~/ 60} hours'
            : '${minutes ~/ 60} h ${minutes % 60} min');

    String whyNoFasting() {
      if (safety.needsParentConsent) return "Fasting isn't part of plans for people under 18.";
      if (safety.pregnancySafeOnly) return "Fasting isn't part of your plan right now, to keep you and baby fueled.";
      return 'Your plan keeps regular, balanced meal times.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Fasting & meal times',
          title: 'Fasting and workout fuel',
        ),
        if (!safety.allowFasting)
          NoticeCard(message: whyNoFasting())
        else ...[
          if (safety.fastingCaution)
            const NoticeCard(
              tone: NoticeTone.caution,
              message: 'Because of your diabetes or medication answer, talk to your doctor '
                  'before trying any fasting schedule.',
            ),
          Question(
            label: 'Interested in intermittent fasting?',
            child: SingleChoiceChips<FastingInterest>(
              options: FastingInterest.values,
              labelOf: (f) => f.label,
              selected: timing.fasting,
              onSelected: (f) => controller.updateMealTiming((m) => m.copyWith(fasting: f)),
            ),
          ),
          if (timing.wantsFasting) ...[
            Question(
              label: 'Which fasting schedule?',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final schedule in FastingSchedule.values) ...[
                    ChoiceCard(
                      label: schedule.label,
                      subtitle: schedule.detail,
                      badge: schedule == FastingSchedule.recommendedStart ? 'Starter' : null,
                      selected: timing.schedule == schedule,
                      onTap: () => controller.updateMealTiming((m) => m.withSchedule(schedule)),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => controller.updateMealTiming(
                        (m) => m.withSchedule(FastingSchedule.recommendedStart),
                      ),
                      child: const Text('Help me choose'),
                    ),
                  ),
                ],
              ),
            ),
            if (timing.hasDailyWindow)
              Question(
                label: 'Your eating window',
                help: 'Set your own start and end times. The schedule above updates to match.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        TimeButton(
                          label: 'Start',
                          value: timing.windowStart,
                          initial: const TimeOfDay(hour: 12, minute: 0),
                          onChanged: (t) => controller.updateMealTiming((m) => m.withStart(t)),
                        ),
                        TimeButton(
                          label: 'End',
                          value: timing.windowEnd,
                          initial: const TimeOfDay(hour: 20, minute: 0),
                          onChanged: (t) => controller.updateMealTiming((m) => m.withEnd(t)),
                        ),
                      ],
                    ),
                    if (windowLength != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'You eat for $windowLength and fast for the rest of the day.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            if (answers.food.rules.contains(FoodRule.seasonalFasts))
              const NoticeCard(
                message: 'During your seasonal fasts, your plan can switch to that schedule instead.',
              ),
          ],
        ],
        Question(
          label: 'Do you need to eat before working out?',
          child: SingleChoiceChips<PreWorkoutFood>(
            options: PreWorkoutFood.values,
            labelOf: (p) => p.label,
            selected: timing.preWorkout,
            onSelected: (p) => controller.updateMealTiming((m) => m.copyWith(preWorkout: p)),
          ),
        ),
        if (outside == true && suggestedStart != null) ...[
          NoticeCard(
            tone: NoticeTone.caution,
            message: 'Your ${exact != null ? exact.format(context) : workoutBand!.label.toLowerCase()} '
                'workouts fall outside your eating '
                'window, but you need to eat first. Start eating at '
                '${suggestedStart.format(context)} instead, or change your workout time in Step 4.',
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: () =>
                  controller.updateMealTiming((m) => m.withStart(suggestedStart)),
              child: Text('Start eating at ${suggestedStart.format(context)}'),
            ),
          ),
        ],
      ],
    );
  }
}
