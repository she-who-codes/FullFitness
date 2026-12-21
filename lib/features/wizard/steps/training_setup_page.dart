import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 5, page 1 — where, quick pick, space, quiet, watch
/// (5.1, 5.2, 5.4, 5.5, 5.6).
class TrainingSetupPage extends ConsumerStatefulWidget {
  const TrainingSetupPage({super.key});

  @override
  ConsumerState<TrainingSetupPage> createState() => _TrainingSetupPageState();
}

class _TrainingSetupPageState extends ConsumerState<TrainingSetupPage> {
  late final TextEditingController _brand = TextEditingController(
    text: ref.read(wizardProvider).answers.equipment.watchBrand,
  );

  @override
  void dispose() {
    _brand.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final equipment = answers.equipment;
    final controller = ref.read(wizardProvider.notifier);
    final today = ref.watch(clockProvider)();
    final safety = SafetyProfile.from(answers, today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Equipment',
          title: 'Where and how will you train?',
        ),
        Question(
          label: 'Where will you work out?',
          help: 'Pick all that apply. You get a version of each workout for each place.',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final place in TrainingPlace.values)
                FilterChip(
                  label: Text(place.label),
                  selected: equipment.places.contains(place),
                  onSelected: (on) {
                    final next = {...equipment.places};
                    on ? next.add(place) : next.remove(place);
                    controller.updateEquipment((e) => e.copyWith(places: next));
                  },
                ),
            ],
          ),
        ),
        Question(
          label: 'What do you have to work with?',
          help: 'This fills in your equipment list on the next screen. You can change it there.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final preset in GearPreset.values) ...[
                ChoiceCard(
                  label: preset.label,
                  subtitle: preset.description,
                  selected: equipment.preset == preset,
                  onTap: () => controller.updateEquipment(
                    (e) => e.copyWith(preset: preset, gear: preset.gear),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        Question(
          label: 'How much space do you have?',
          help: 'Small means no room to jump or lunge far.',
          child: SingleChoiceChips<SpaceSize>(
            options: SpaceSize.values,
            labelOf: (s) => s.label,
            selected: equipment.space,
            onSelected: (s) => controller.updateEquipment((e) => e.copyWith(space: s)),
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Quiet workouts'),
          subtitle: const Text('No jumping or dropping weights'),
          value: equipment.quiet,
          onChanged: (on) => controller.updateEquipment((e) => e.copyWith(quiet: on)),
        ),
        if (!equipment.allowsJumping)
          const NoticeCard(message: "We'll leave out jumps and other high-impact moves."),
        Question(
          label: 'Do you have a heart-rate monitor or fitness watch?',
          child: SingleChoiceChips<bool>(
            options: const [true, false],
            labelOf: (has) => has ? 'Yes' : 'No',
            selected: equipment.hasWatch,
            onSelected: (has) => controller.updateEquipment((e) => e.copyWith(hasWatch: has)),
          ),
        ),
        if (equipment.hasWatch ?? false) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _brand,
            decoration: const InputDecoration(
              labelText: 'Which one? (optional)',
              hintText: 'e.g. Apple Watch, Fitbit, Garmin',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => controller.updateEquipment((e) => e.copyWith(watchBrand: v.trim())),
          ),
          if (safety.heartRateCaution)
            const NoticeCard(
              message: 'Because of your medication answer, your plan will guide intensity '
                  'by how hard a workout feels, not by heart-rate zones.',
            ),
        ],
      ],
    );
  }
}
