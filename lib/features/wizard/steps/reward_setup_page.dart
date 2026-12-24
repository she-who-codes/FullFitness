import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 10, page 1 — reward types, budget, what counts (10.1, 10.3, 10.4).
class RewardSetupPage extends ConsumerWidget {
  const RewardSetupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final rewards = answers.rewards;
    final controller = ref.read(wizardProvider.notifier);
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final gentle = safety.gentleMode;
    final signals = rewards.effectiveSignals(gentleMode: gentle);
    final signalOptions =
        RewardSignal.values.where((s) => !gentle || s != RewardSignal.mealsOnPlan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Rewards',
          title: 'What keeps you going?',
          supporting: 'Rewards come from showing up over time, not single small actions, '
              'so each one means something.',
        ),
        Question(
          label: 'What kinds of rewards motivate you?',
          help: 'Pick any.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in RewardType.values)
                FilterChip(
                  label: Text(type.label),
                  selected: rewards.types.contains(type),
                  onSelected: (on) => controller.updateRewards(
                    (r) => r.copyWith(types: toggled(r.types, type, on)),
                  ),
                ),
            ],
          ),
        ),
        Question(
          label: "What's your reward budget?",
          child: SingleChoiceChips<RewardBudget>(
            options: RewardBudget.values,
            labelOf: (b) => b.label,
            selected: rewards.budget,
            onSelected: (b) => controller.updateRewards((r) => r.copyWith(budget: b)),
          ),
        ),
        if (safety.needsParentConsent)
          const NoticeCard(message: 'Set up any rewards that cost money together with a parent.'),
        Question(
          label: 'What should count toward rewards?',
          help: 'These make up your progress score each week and phase.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final signal in signalOptions)
                FilterChip(
                  label: Text(signal.manualInV1 ? '${signal.label} (log it yourself)' : signal.label),
                  selected: signals.contains(signal),
                  onSelected: (on) => controller.updateRewards(
                    (r) => r.copyWith(signals: toggled(signals, signal, on)),
                  ),
                ),
            ],
          ),
        ),
        if (signals.isEmpty)
          const NoticeCard(
            tone: NoticeTone.caution,
            message: 'Pick at least one, or there will be nothing to earn rewards from.',
          ),
      ],
    );
  }
}
