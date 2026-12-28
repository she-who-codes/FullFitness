import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 11, page 1 — coach style, top 3 motivations, motivators
/// (11.1–11.3).
class CoachPage extends ConsumerWidget {
  const CoachPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final coaching = answers.coaching;
    final controller = ref.read(wizardProvider.notifier);
    final gentle = SafetyProfile.from(answers, ref.watch(clockProvider)()).gentleMode;
    final style = coaching.effectiveStyle(gentleMode: gentle);
    final ranked = coaching.effectiveMotivations(gentleMode: gentle);
    final motivators = coaching.effectiveMotivators(gentleMode: gentle);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Motivation & check-ins',
          title: 'Pick your coach',
          supporting: 'This is the voice of every message you get. You can change it anytime.',
        ),
        const SizedBox(height: 20),
        for (final option in CoachStyle.values.where((s) => !gentle || s.gentleOk)) ...[
          ChoiceCard(
            label: option.label,
            subtitle: option.detail,
            selected: option == style,
            onTap: () => controller.updateCoaching((c) => c.copyWith(style: option)),
          ),
          const SizedBox(height: 8),
        ],
        if (style != null)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sounds like',
                  style: text.labelMedium?.copyWith(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: 4),
                Text(
                  style.preview,
                  style: text.bodyLarge?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        Question(
          label: 'What motivates you most?',
          help: 'Tap up to 3, most important first. Tap again to remove.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in Motivation.values.where((m) => !gentle || m.gentleOk))
                FilterChip(
                  showCheckmark: false,
                  avatar: ranked.contains(m)
                      ? CircleAvatar(
                          backgroundColor: scheme.primary,
                          child: Text(
                            '${ranked.indexOf(m) + 1}',
                            style: text.labelSmall?.copyWith(color: scheme.onPrimary),
                          ),
                        )
                      : null,
                  label: Text(m.label),
                  selected: ranked.contains(m),
                  onSelected: (_) => controller.updateCoaching((c) => c.toggleMotivation(m)),
                ),
            ],
          ),
        ),
        Question(
          label: 'Which motivators do you want?',
          help: 'Pick any. These shape your daily feed.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in Motivator.values.where((m) => !gentle || m.gentleOk))
                FilterChip(
                  label: Text(m.label),
                  selected: motivators.contains(m),
                  onSelected: (on) => controller.updateCoaching(
                    (c) => c.copyWith(motivators: toggled(c.motivators, m, on)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
