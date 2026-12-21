import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/chip_choices.dart';
import '../widgets/choice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 9 — diet approach, free-meal days, special occasions, what to do
/// after an unplanned meal (9.1–9.4). Gentle mode shows only 80/20, 70/30
/// and Guidelines only, and skips 9.4.
class DietRulesPage extends ConsumerStatefulWidget {
  const DietRulesPage({super.key});

  @override
  ConsumerState<DietRulesPage> createState() => _DietRulesPageState();
}

class _DietRulesPageState extends ConsumerState<DietRulesPage> {
  final _occasionName = TextEditingController();
  DateTime? _occasionDate;

  @override
  void dispose() {
    _occasionName.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occasionDate ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: 'Occasion date',
    );
    if (picked != null) setState(() => _occasionDate = picked);
  }

  void _addOccasion() {
    final name = _occasionName.text.trim();
    final date = _occasionDate;
    if (name.isEmpty || date == null) return;
    ref.read(wizardProvider.notifier).updateDietRules(
          (r) => r.copyWith(occasions: [...r.occasions, Occasion(name, date)]),
        );
    _occasionName.clear();
    setState(() => _occasionDate = null);
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final rules = answers.dietRules;
    final controller = ref.read(wizardProvider.notifier);
    final today = ref.watch(clockProvider)();
    final gentle = SafetyProfile.from(answers, today).gentleMode;
    final approach = rules.effectiveApproach(gentleMode: gentle);
    final mealsPerDay = answers.mealTiming.mealsPerDay;
    final oneDayOnly = approach == DietApproach.freeMeal || approach == DietApproach.freeDay;
    final dates = MaterialLocalizations.of(context);

    String subtitle(DietApproach a) {
      final count = a.offPlanMealsPerWeek(mealsPerDay);
      if (count == null || count == 0 || a == DietApproach.freeMeal) return a.detail;
      return '${a.detail} · about $count off-plan ${count == 1 ? 'meal' : 'meals'} a week';
    }

    void pickDay(Weekday day, bool on) {
      controller.updateDietRules((r) {
        if (!on) return r.copyWith(freeDays: toggled(r.freeDays, day, false));
        final days = oneDayOnly ? {day} : toggled(r.freeDays, day, true);
        return r.copyWith(freeDays: days, spreadOut: false);
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Diet rules',
          title: 'How strict do you want to be?',
          supporting: 'Off-plan meals are planned in, so enjoying them still counts as '
              'following your plan.',
        ),
        const SizedBox(height: 20),
        for (final option in DietApproach.values.where((a) => !gentle || a.gentleOk)) ...[
          ChoiceCard(
            label: option.label,
            subtitle: subtitle(option),
            badge: option == DietApproach.recommended ? 'Recommended' : null,
            selected: option == approach,
            onTap: () => controller.updateDietRules(
              (r) => r.copyWith(
                approach: option,
                freeDays: (option == DietApproach.freeMeal || option == DietApproach.freeDay)
                    ? r.freeDays.take(1).toSet()
                    : r.freeDays,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (approach.hasFreeMeals)
          Question(
            label: oneDayOnly ? 'Which day?' : 'Which days for your off-plan meals?',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in Weekday.values)
                  FilterChip(
                    label: Text(day.label),
                    selected: rules.freeDays.contains(day),
                    onSelected: (on) => pickDay(day, on),
                  ),
                FilterChip(
                  label: const Text('Let the app spread them out'),
                  selected: rules.spreadOut,
                  onSelected: (on) => controller.updateDietRules(
                    (r) => r.copyWith(spreadOut: on, freeDays: on ? <Weekday>{} : r.freeDays),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Plan around special occasions'),
          subtitle: const Text('Birthdays, holidays, trips. Those days flex automatically.'),
          value: rules.planOccasions,
          onChanged: (on) => controller.updateDietRules((r) => r.copyWith(planOccasions: on)),
        ),
        if (rules.planOccasions) ...[
          for (final occasion in rules.occasions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.celebration_outlined),
              title: Text(occasion.name),
              subtitle: Text(dates.formatMediumDate(occasion.date)),
              trailing: IconButton(
                tooltip: 'Remove ${occasion.name}',
                icon: const Icon(Icons.close),
                onPressed: () => controller.updateDietRules(
                  (r) => r.copyWith(occasions: [...r.occasions]..remove(occasion)),
                ),
              ),
            ),
          TextField(
            controller: _occasionName,
            decoration: const InputDecoration(
              labelText: 'Occasion',
              hintText: "e.g. Mom's birthday",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _occasionDate == null ? 'Date' : dates.formatMediumDate(_occasionDate!),
                ),
                onPressed: () => _pickDate(today),
              ),
              const Spacer(),
              FilledButton.tonal(onPressed: _addOccasion, child: const Text('Add')),
            ],
          ),
        ],
        if (!gentle)
          Question(
            label: "If you eat off-plan when you didn't mean to, what should we do?",
            child: SingleChoiceChips<OffPlanResponse>(
              options: OffPlanResponse.values,
              labelOf: (o) => o.label,
              selected: rules.effectiveOffPlan(gentleMode: false),
              onSelected: (o) => controller.updateDietRules((r) => r.copyWith(offPlan: o)),
            ),
          ),
      ],
    );
  }
}
