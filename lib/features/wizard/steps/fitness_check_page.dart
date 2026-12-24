import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/notice_card.dart';
import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 6, page 2 — the fitness check (6.3). Required before the first
/// progress test, not during setup, so "Do it later" is allowed. Health
/// answers swap in safer versions, and a pending clearance holds the check.
class FitnessCheckPage extends ConsumerStatefulWidget {
  const FitnessCheckPage({super.key});

  @override
  ConsumerState<FitnessCheckPage> createState() => _FitnessCheckPageState();
}

class _FitnessCheckPageState extends ConsumerState<FitnessCheckPage> {
  double? _mileMinutes;
  double? _mileSeconds;

  @override
  void initState() {
    super.initState();
    final total = ref.read(wizardProvider).answers.workout.fitnessCheck.mileSeconds;
    if (total != null) {
      _mileMinutes = (total ~/ 60).toDouble();
      _mileSeconds = (total % 60).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final safer = safety.saferFitnessTests;
    final stored = answers.workout.fitnessCheck;
    final check = safer ? stored.saferVersions() : stored;

    // Every change keeps the safer versions when they apply.
    void save(FitnessCheck Function(FitnessCheck c) change) {
      controller.updateFitnessCheck((c) {
        final next = change(c);
        return safer ? next.saferVersions() : next;
      });
    }

    void setMile() {
      final total = (_mileMinutes == null && _mileSeconds == null)
          ? null
          : ((_mileMinutes ?? 0) * 60 + (_mileSeconds ?? 0)).round();
      save((c) => c.copyWith(mileSeconds: total));
    }

    int? whole(double? v) => v?.round();

    const header = StepHeader(
      section: 'Workout preferences',
      title: 'Quick fitness check',
      supporting: 'About 10 minutes. These are your starting point, and you will retake '
          'them at the end of each phase to see your progress.',
    );

    if (safety.holdFitnessCheck) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          NoticeCard(
            tone: NoticeTone.caution,
            message: "We'll hold your fitness check until your doctor gives the okay. "
                "Confirm it in Settings and we'll walk you through it then.",
          ),
        ],
      );
    }

    Widget test({
      required FitnessTest id,
      required String label,
      required String how,
      required Widget input,
    }) {
      final skipped = check.skipped.contains(id);
      return Question(
        label: label,
        help: how,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              ignoring: skipped,
              child: Opacity(opacity: skipped ? 0.4 : 1, child: input),
            ),
            const SizedBox(height: 8),
            FilterChip(
              label: const Text("Can't do this one"),
              selected: skipped,
              onSelected: (on) {
                final next = {...check.skipped};
                on ? next.add(id) : next.remove(id);
                save((c) => c.copyWith(skipped: next));
              },
            ),
          ],
        ),
      );
    }

    final pushUpStyles = safer
        ? const [PushUpStyle.wall, PushUpStyle.knee]
        : PushUpStyle.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Do it later'),
          subtitle: const Text("I'll do it before my first progress test"),
          value: check.later,
          onChanged: (on) => save((c) => c.copyWith(later: on)),
        ),
        if (check.later)
          const NoticeCard(
            message: "No problem. We'll remind you before your first progress test, "
                'so you have a starting point to compare against.',
          )
        else ...[
          NoticeCard(
            tone: safer ? NoticeTone.caution : NoticeTone.info,
            message: safer
                ? 'We picked gentler versions of these tests for you. Only do the ones '
                    "you feel okay doing, and mark the rest \"Can't do this one\"."
                : 'Rest a minute or two between tests. Stop if anything hurts.',
          ),
          test(
            id: FitnessTest.pushUps,
            label: 'Push-ups in a row',
            how: 'Go until you can no longer keep good form.',
            input: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<PushUpStyle>(
                  showSelectedIcon: false,
                  segments: [
                    for (final style in pushUpStyles)
                      ButtonSegment(value: style, label: Text(style.label)),
                  ],
                  selected: {check.pushUpStyle},
                  onSelectionChanged: (v) => save((c) => c.copyWith(pushUpStyle: v.first)),
                ),
                const SizedBox(height: 12),
                NumberField(
                  label: 'Push-ups',
                  value: check.pushUps?.toDouble(),
                  onChanged: (v) => save((c) => c.copyWith(pushUps: whole(v))),
                ),
              ],
            ),
          ),
          test(
            id: FitnessTest.squats,
            label: safer ? 'Chair squats in 60 seconds' : 'Bodyweight squats in 60 seconds',
            how: safer
                ? 'Sit down onto a sturdy chair and stand back up. Use your hands if you need to.'
                : 'Sit back like into a chair, thighs about level with the floor, then stand.',
            input: NumberField(
              label: 'Squats',
              value: check.squats?.toDouble(),
              onChanged: (v) => save((c) => c.copyWith(squats: whole(v))),
            ),
          ),
          test(
            id: FitnessTest.plank,
            label: 'Plank hold',
            how: safer
                ? 'Forearms on a counter or the floor, on your knees if needed. Time how long you hold it.'
                : 'On forearms and toes (or knees), body in a straight line. Time how long you hold it.',
            input: NumberField(
              label: 'Seconds',
              suffix: 'sec',
              value: check.plankSeconds?.toDouble(),
              onChanged: (v) => save((c) => c.copyWith(plankSeconds: whole(v))),
            ),
          ),
          test(
            id: FitnessTest.mile,
            label: safer ? '1 mile (1.6 km) walk' : '1 mile (1.6 km) walk or run',
            how: 'At a steady pace you could keep up. A track, treadmill or phone app works.',
            input: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!safer) ...[
                  SegmentedButton<MileMode>(
                    showSelectedIcon: false,
                    segments: [
                      for (final mode in MileMode.values)
                        ButtonSegment(value: mode, label: Text(mode.label)),
                    ],
                    selected: {check.mileMode},
                    onSelectionChanged: (v) => save((c) => c.copyWith(mileMode: v.first)),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: NumberField(
                        label: 'Minutes',
                        suffix: 'min',
                        value: _mileMinutes,
                        onChanged: (v) {
                          _mileMinutes = v;
                          setMile();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumberField(
                        label: 'Seconds',
                        suffix: 'sec',
                        value: _mileSeconds,
                        onChanged: (v) {
                          _mileSeconds = v;
                          setMile();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
