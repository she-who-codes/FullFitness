import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 2, page 2 — pain areas and mobility needs (2.3, 2.4).
class HealthBodyPage extends ConsumerStatefulWidget {
  const HealthBodyPage({super.key});

  @override
  ConsumerState<HealthBodyPage> createState() => _HealthBodyPageState();
}

class _HealthBodyPageState extends ConsumerState<HealthBodyPage> {
  late final TextEditingController _painOther = TextEditingController(
    text: ref.read(wizardProvider).answers.health.painOther,
  );
  late final TextEditingController _mobilityOther = TextEditingController(
    text: ref.read(wizardProvider).answers.health.mobilityOther,
  );

  @override
  void dispose() {
    _painOther.dispose();
    _mobilityOther.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final health = ref.watch(wizardProvider.select((s) => s.answers.health));
    final controller = ref.read(wizardProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Health & safety',
          title: 'Anything we should work around?',
          supporting: "We'll swap out moves that load these areas and pick versions that work for you.",
        ),
        Question(
          label: 'Any injuries or areas that hurt?',
          child: MultiChoiceChips<BodyArea>(
            options: BodyArea.values,
            labelOf: (a) => a.label,
            selected: health.painAreas,
            noneSelected: health.noPain,
            onChanged: (set, none) => controller.updateHealth(
              (h) => h.copyWith(painAreas: set, noPain: none),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _painOther,
          decoration: const InputDecoration(
            labelText: 'Somewhere else? (optional)',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => controller.updateHealth((h) => h.copyWith(painOther: v.trim())),
        ),
        Question(
          label: 'Any disabilities or mobility limits we should plan around?',
          child: MultiChoiceChips<MobilityNeed>(
            options: MobilityNeed.values,
            labelOf: (m) => m.label,
            selected: health.mobility,
            noneSelected: health.noMobility,
            onChanged: (set, none) => controller.updateHealth(
              (h) => h.copyWith(mobility: set, noMobility: none),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _mobilityOther,
          decoration: const InputDecoration(
            labelText: 'Anything else? (optional)',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => controller.updateHealth((h) => h.copyWith(mobilityOther: v.trim())),
        ),
      ],
    );
  }
}
