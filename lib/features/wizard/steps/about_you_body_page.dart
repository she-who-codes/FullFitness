import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/number_field.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 1, page 2 — height, weight, waist (1.5, 1.6, 1.10).
/// Values are stored in metric; this page shows the person's units.
class AboutYouBodyPage extends ConsumerStatefulWidget {
  const AboutYouBodyPage({super.key});

  @override
  ConsumerState<AboutYouBodyPage> createState() => _AboutYouBodyPageState();
}

class _AboutYouBodyPageState extends ConsumerState<AboutYouBodyPage> {
  double? _feet;
  double? _inches;

  @override
  void initState() {
    super.initState();
    final cm = ref.read(wizardProvider).answers.aboutYou.heightCm;
    if (cm != null) {
      final (feet, inches) = Convert.cmToFeetInches(cm);
      _feet = feet.toDouble();
      _inches = inches.toDouble();
    }
  }

  void _setImperialHeight() {
    final cm = (_feet == null && _inches == null)
        ? null
        : Convert.feetInchesToCm(_feet ?? 0, _inches ?? 0);
    ref.read(wizardProvider.notifier).updateAboutYou((a) => a.copyWith(heightCm: cm));
  }

  @override
  Widget build(BuildContext context) {
    final about = ref.watch(wizardProvider.select((s) => s.answers.aboutYou));
    final controller = ref.read(wizardProvider.notifier);
    final imperial = about.units == Units.imperial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'About you',
          title: 'Your measurements',
          supporting: 'Used for your calorie needs and to track progress. Only you see these.',
        ),
        Question(
          label: 'How tall are you?',
          child: imperial
              ? Row(
                  children: [
                    Expanded(
                      child: NumberField(
                        label: 'Feet',
                        suffix: 'ft',
                        value: _feet,
                        onChanged: (v) {
                          _feet = v;
                          _setImperialHeight();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NumberField(
                        label: 'Inches',
                        suffix: 'in',
                        value: _inches,
                        onChanged: (v) {
                          _inches = v;
                          _setImperialHeight();
                        },
                      ),
                    ),
                  ],
                )
              : NumberField(
                  label: 'Height',
                  suffix: 'cm',
                  value: about.heightCm,
                  onChanged: (v) => controller.updateAboutYou((a) => a.copyWith(heightCm: v)),
                ),
        ),
        Question(
          label: 'What do you weigh today?',
          child: NumberField(
            label: 'Weight',
            suffix: imperial ? 'lb' : 'kg',
            decimals: true,
            value: about.weightKg == null
                ? null
                : (imperial ? Convert.kgToPounds(about.weightKg!) : about.weightKg),
            onChanged: (v) => controller.updateAboutYou(
              (a) => a.copyWith(
                weightKg: v == null ? null : (imperial ? Convert.poundsToKg(v) : v),
              ),
            ),
          ),
        ),
        Question(
          label: 'Waist measurement',
          optional: true,
          help: 'Measure around your belly button. Shows progress the scale can miss.',
          child: NumberField(
            label: 'Waist',
            suffix: imperial ? 'in' : 'cm',
            decimals: true,
            value: about.waistCm == null
                ? null
                : (imperial ? Convert.cmToInches(about.waistCm!) : about.waistCm),
            onChanged: (v) => controller.updateAboutYou(
              (a) => a.copyWith(
                waistCm: v == null ? null : (imperial ? Convert.inchesToCm(v) : v),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
