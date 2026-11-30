import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../safety/safety_profile.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 1, page 1 — name, birth date, units, sex for calorie math (1.1–1.4).
class AboutYouBasicsPage extends ConsumerStatefulWidget {
  const AboutYouBasicsPage({super.key});

  @override
  ConsumerState<AboutYouBasicsPage> createState() => _AboutYouBasicsPageState();
}

class _AboutYouBasicsPageState extends ConsumerState<AboutYouBasicsPage> {
  late final TextEditingController _name = TextEditingController(
    text: ref.read(wizardProvider).answers.aboutYou.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate(DateTime? current, DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.input,
      initialDate: current ?? DateTime(today.year - 30, today.month, today.day),
      firstDate: DateTime(today.year - 110),
      lastDate: today,
      helpText: 'Date of birth',
    );
    if (picked != null) {
      ref.read(wizardProvider.notifier).updateAboutYou((a) => a.copyWith(birthDate: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final about = ref.watch(wizardProvider.select((s) => s.answers.aboutYou));
    final controller = ref.read(wizardProvider.notifier);
    final today = ref.watch(clockProvider)();
    final age = about.ageOn(today);
    final localizations = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'About you',
          title: "Let's start with the basics",
          supporting: 'This sets up your calorie math and keeps your plan safe for your age.',
        ),
        Question(
          label: 'What should we call you?',
          child: TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'First name',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) =>
                controller.updateAboutYou((a) => a.copyWith(name: value.trim())),
          ),
        ),
        Question(
          label: "What's your date of birth?",
          child: OutlinedButton.icon(
            icon: const Icon(Icons.cake_outlined),
            label: Text(
              about.birthDate == null
                  ? 'Choose date'
                  : localizations.formatMediumDate(about.birthDate!),
            ),
            onPressed: () => _pickBirthDate(about.birthDate, today),
          ),
        ),
        if (age != null && age < SafetyProfile.minimumAge)
          const NoticeCard(
            tone: NoticeTone.caution,
            message: 'FullFitness is for ages 12 and up.',
          )
        else if (age != null && age < SafetyProfile.adultAge)
          const NoticeCard(
            message: "Because you're under 18, a parent or guardian will need to "
                "give permission. Your plan won't include calorie cutting or fasting.",
          ),
        Question(
          label: 'Which units do you prefer?',
          child: SegmentedButton<Units>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Units.imperial, label: Text('lb · ft/in')),
              ButtonSegment(value: Units.metric, label: Text('kg · cm')),
            ],
            selected: {about.units},
            onSelectionChanged: (value) =>
                controller.updateAboutYou((a) => a.copyWith(units: value.first)),
          ),
        ),
        Question(
          label: 'Sex used for calorie calculations',
          help: 'Calorie formulas differ slightly. "Prefer not to say" uses an average.',
          child: SegmentedButton<CalorieSex>(
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            segments: [
              for (final sex in CalorieSex.values)
                ButtonSegment(value: sex, label: Text(sex.label)),
            ],
            selected: {if (about.sex != null) about.sex!},
            onSelectionChanged: (value) => controller.updateAboutYou(
              (a) => a.copyWith(sex: value.isEmpty ? null : value.first),
            ),
          ),
        ),
      ],
    );
  }
}
