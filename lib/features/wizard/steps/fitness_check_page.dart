import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/notice_card.dart';
import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 6, page 2 — the required fitness check (6.3). Each test needs a
/// result or "Can't do this one", so nobody is pushed into an unsafe test.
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

  void _setMile() {
    final total = (_mileMinutes == null && _mileSeconds == null)
        ? null
        : ((_mileMinutes ?? 0) * 60 + (_mileSeconds ?? 0)).round();
    ref.read(wizardProvider.notifier).updateFitnessCheck((c) => c.copyWith(mileSeconds: total));
  }

  void _setSkipped(FitnessTest test, bool skip) {
    ref.read(wizardProvider.notifier).updateFitnessCheck((c) {
      final skipped = {...c.skipped};
      skip ? skipped.add(test) : skipped.remove(test);
      return c.copyWith(skipped: skipped);
    });
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final check = answers.workout.fitnessCheck;
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final careful = safety.needsClearance ||
        safety.pregnancySafeOnly ||
        safety.mobilityNeeds.isNotEmpty ||
        safety.avoidAreas.isNotEmpty;

    int? whole(double? v) => v?.round();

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
              onSelected: (on) => _setSkipped(id, on),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Workout preferences',
          title: 'Quick fitness check',
          supporting: 'About 10 minutes. These are your starting point, and you will retake '
              'them at the end of each phase to see your progress.',
        ),
        NoticeCard(
          tone: careful ? NoticeTone.caution : NoticeTone.info,
          message: careful
              ? 'Only do the tests you feel okay doing, and stop if anything hurts. '
                  "Mark the rest \"Can't do this one\"."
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
                  for (final style in PushUpStyle.values)
                    ButtonSegment(value: style, label: Text(style.label)),
                ],
                selected: {check.pushUpStyle},
                onSelectionChanged: (v) =>
                    controller.updateFitnessCheck((c) => c.copyWith(pushUpStyle: v.first)),
              ),
              const SizedBox(height: 12),
              NumberField(
                label: 'Push-ups',
                value: check.pushUps?.toDouble(),
                onChanged: (v) => controller.updateFitnessCheck((c) => c.copyWith(pushUps: whole(v))),
              ),
            ],
          ),
        ),
        test(
          id: FitnessTest.squats,
          label: 'Bodyweight squats in 60 seconds',
          how: 'Sit back like into a chair, thighs about level with the floor, then stand.',
          input: NumberField(
            label: 'Squats',
            value: check.squats?.toDouble(),
            onChanged: (v) => controller.updateFitnessCheck((c) => c.copyWith(squats: whole(v))),
          ),
        ),
        test(
          id: FitnessTest.plank,
          label: 'Plank hold',
          how: 'On forearms and toes (or knees), body in a straight line. Time how long you hold it.',
          input: NumberField(
            label: 'Seconds',
            suffix: 'sec',
            value: check.plankSeconds?.toDouble(),
            onChanged: (v) =>
                controller.updateFitnessCheck((c) => c.copyWith(plankSeconds: whole(v))),
          ),
        ),
        test(
          id: FitnessTest.mile,
          label: '1 mile (1.6 km) walk or run',
          how: 'At a steady pace you could keep up. A track, treadmill or phone app works.',
          input: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<MileMode>(
                showSelectedIcon: false,
                segments: [
                  for (final mode in MileMode.values)
                    ButtonSegment(value: mode, label: Text(mode.label)),
                ],
                selected: {check.mileMode},
                onSelectionChanged: (v) =>
                    controller.updateFitnessCheck((c) => c.copyWith(mileMode: v.first)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: NumberField(
                      label: 'Minutes',
                      suffix: 'min',
                      value: _mileMinutes,
                      onChanged: (v) {
                        _mileMinutes = v;
                        _setMile();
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
                        _setMile();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
