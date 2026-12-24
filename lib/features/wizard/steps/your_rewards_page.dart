import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 10, page 2 — name your rewards for each tier (10.2), and see
/// exactly how each one is earned.
class YourRewardsPage extends ConsumerStatefulWidget {
  const YourRewardsPage({super.key});

  @override
  ConsumerState<YourRewardsPage> createState() => _YourRewardsPageState();
}

class _YourRewardsPageState extends ConsumerState<YourRewardsPage> {
  late final Map<RewardTier, TextEditingController> _fields = {
    for (final tier in RewardTier.values)
      tier: TextEditingController(
        text: ref.read(wizardProvider).answers.rewards.rewardFor(tier),
      ),
  };

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _set(RewardTier tier, String value) {
    ref.read(wizardProvider.notifier).updateRewards((r) => r.withReward(tier, value.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final safety = SafetyProfile.from(answers, ref.watch(clockProvider)());
    final length = answers.planLength;
    final planned = answers.schedule.daysPerWeek;
    final needed = RewardRules.workoutsNeeded(planned);
    final tiers = RewardTier.values
        .where((t) => t != RewardTier.phase || RewardRules.hasPhaseTier(length))
        .toList();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    String howEarned(RewardTier tier) => switch (tier) {
          RewardTier.weekly =>
            'Each week: $needed of your $planned workouts and ${RewardRules.checkInsNeeded} check-ins.',
          RewardTier.phase =>
            'Every 3 weeks: on track for most of the phase, or beat your fitness check.',
          RewardTier.finish => 'When you finish your ${length.label} plan.',
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Rewards',
          title: 'Name your rewards',
          supporting: 'Pick something you will actually look forward to. Tap an idea or type your own.',
        ),
        for (final tier in tiers)
          Question(
            label: '${tier.label} (${tier.size})',
            help: howEarned(tier),
            optional: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _fields[tier],
                  decoration: InputDecoration(
                    labelText: 'My ${tier.label.toLowerCase()} reward',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => _set(tier, v),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final idea in ideasFor(tier, answers.rewards.budget,
                        gentleMode: safety.gentleMode))
                      ActionChip(
                        label: Text(idea.label),
                        onPressed: () {
                          _fields[tier]!.text = idea.label;
                          _set(tier, idea.label);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Comeback bonus', style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                'Missed a few days? Get back to it within 3 days of slipping and you earn a '
                'comeback badge. A missed week means "get back in", never "start over".',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
