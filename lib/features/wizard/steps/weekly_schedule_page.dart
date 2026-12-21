import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../widgets/time_button.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 4, page 2 — days, session length, time of day, rest days and
/// schedule constraints (4.3–4.8).
class WeeklySchedulePage extends ConsumerWidget {
  const WeeklySchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(wizardProvider.select((s) => s.answers.schedule));
    final controller = ref.read(wizardProvider.notifier);
    final theme = Theme.of(context);
    final count = schedule.daysPerWeek;
    final picked = schedule.days.length;

    void toggleDay(Weekday day, bool on) {
      final next = {...schedule.days};
      on ? next.add(day) : next.remove(day);
      controller.updateSchedule((s) => s.copyWith(days: next));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Plan & schedule',
          title: 'What does your week look like?',
        ),
        Question(
          label: 'How many days a week can you work out?',
          help: 'New to working out? 3–4 days is a great start.',
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: count.toDouble(),
                  min: 2,
                  max: 7,
                  divisions: 5,
                  label: '$count days',
                  onChanged: (v) {
                    final days = v.round();
                    controller.updateSchedule(
                      (s) => s.copyWith(daysPerWeek: days, days: Weekday.spreadFor(days)),
                    );
                  },
                ),
              ),
              SizedBox(
                width: 64,
                child: Text('$count days', style: theme.textTheme.titleMedium),
              ),
            ],
          ),
        ),
        Question(
          label: 'Which days work best?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in Weekday.values)
                    FilterChip(
                      label: Text(day.label),
                      selected: schedule.days.contains(day),
                      onSelected: (on) => toggleDay(day, on),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  schedule.daysMatchCount
                      ? '$picked of $count days picked'
                      : 'Pick $count days · $picked picked',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: schedule.daysMatchCount
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
        Question(
          label: 'How long can each workout be?',
          child: SingleChoiceChips<SessionLength>(
            options: SessionLength.values,
            labelOf: (o) => o.label,
            selected: schedule.sessionLength,
            onSelected: (o) => controller.updateSchedule((s) => s.copyWith(sessionLength: o)),
          ),
        ),
        Question(
          label: 'When do you prefer to work out?',
          child: SingleChoiceChips<WorkoutTime>(
            options: WorkoutTime.values,
            labelOf: (o) => o.label,
            selected: schedule.workoutTime,
            onSelected: (o) => controller.updateSchedule(
              (s) => s.copyWith(workoutTime: o, workoutClock: o == WorkoutTime.varies ? null : s.workoutClock),
            ),
          ),
        ),
        if (schedule.workoutTime != null && schedule.workoutTime != WorkoutTime.varies) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TimeButton(
              label: 'Exact time (optional)',
              value: schedule.workoutClock,
              initial: typicalTimeOf(schedule.workoutTime) ?? const TimeOfDay(hour: 8, minute: 0),
              onChanged: (t) => controller.updateSchedule((s) => s.copyWith(workoutClock: t)),
            ),
          ),
        ],
        Question(
          label: 'What do you want on rest days?',
          child: SingleChoiceChips<RestDayStyle>(
            options: RestDayStyle.values,
            labelOf: (o) => o.label,
            selected: schedule.restDays,
            onSelected: (o) => controller.updateSchedule((s) => s.copyWith(restDays: o)),
          ),
        ),
        Question(
          label: 'Anything that makes your schedule tricky?',
          help: "We'll add short backup workouts for busy days.",
          child: MultiChoiceChips<ScheduleConstraint>(
            options: ScheduleConstraint.values,
            labelOf: (o) => o.label,
            selected: schedule.constraints,
            noneSelected: schedule.noConstraints,
            onChanged: (set, none) => controller.updateSchedule(
              (s) => s.copyWith(constraints: set, noConstraints: none),
            ),
          ),
        ),
      ],
    );
  }
}
