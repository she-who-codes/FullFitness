import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/notice_card.dart';
import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 5, page 2 — the full equipment list, grouped (5.3).
class EquipmentListPage extends ConsumerWidget {
  const EquipmentListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final equipment = answers.equipment;
    final imperial = answers.aboutYou.units == Units.imperial;
    final controller = ref.read(wizardProvider.notifier);

    void toggle(Gear gear, bool on) {
      final next = {...equipment.gear};
      on ? next.add(gear) : next.remove(gear);
      controller.updateEquipment((e) => e.copyWith(gear: next));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeader(
          section: 'Equipment',
          title: 'What equipment do you have?',
          supporting: equipment.preset == GearPreset.fullGym
              ? 'We picked everything a typical gym has. Untick anything yours is missing.'
              : 'Tap everything you can use. Your plan only uses what you pick.',
        ),
        for (final group in GearGroup.values)
          Question(
            label: group.label,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final gear in Gear.inGroup(group))
                  FilterChip(
                    label: Text(gear.label),
                    selected: equipment.gear.contains(gear),
                    onSelected: (on) => toggle(gear, on),
                  ),
              ],
            ),
          ),
        if (equipment.gear.contains(Gear.adjustableDumbbells))
          Question(
            label: 'Heaviest weight on your adjustable dumbbells',
            optional: true,
            child: NumberField(
              key: ValueKey(imperial),
              label: 'Per dumbbell',
              suffix: imperial ? 'lb' : 'kg',
              decimals: true,
              value: equipment.heaviestDumbbellKg == null
                  ? null
                  : (imperial
                      ? Convert.kgToPounds(equipment.heaviestDumbbellKg!)
                      : equipment.heaviestDumbbellKg),
              onChanged: (v) => controller.updateEquipment(
                (e) => e.copyWith(
                  heaviestDumbbellKg: v == null ? null : (imperial ? Convert.poundsToKg(v) : v),
                ),
              ),
            ),
          ),
        if (equipment.bodyweightOnly)
          const NoticeCard(
            message: 'No equipment is fine. Your plan will use bodyweight moves you can do anywhere.',
          ),
      ],
    );
  }
}
