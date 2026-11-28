import 'package:flutter/widgets.dart';

import 'steps/goals_step.dart';
import 'steps/kitchen_comfort_step.dart';
import 'steps/placeholder_step.dart';

class WizardStepDef {
  const WizardStepDef(this.section, this.builder);

  final String section;
  final WidgetBuilder builder;
}

/// The 12 wizard steps, in order (design doc, Overview).
final wizardSteps = <WizardStepDef>[
  WizardStepDef('About you', (_) => const PlaceholderStep(section: 'About you', docStep: 1)),
  WizardStepDef('Health & safety', (_) => const PlaceholderStep(section: 'Health & safety', docStep: 2)),
  WizardStepDef('Goals', (_) => const GoalsStep()),
  WizardStepDef('Plan & schedule', (_) => const PlaceholderStep(section: 'Plan & schedule', docStep: 4)),
  WizardStepDef('Equipment', (_) => const PlaceholderStep(section: 'Equipment', docStep: 5)),
  WizardStepDef('Workout preferences', (_) => const PlaceholderStep(section: 'Workout preferences', docStep: 6)),
  WizardStepDef('Food · your kitchen', (_) => const KitchenComfortStep()),
  WizardStepDef('Fasting & meal times', (_) => const PlaceholderStep(section: 'Fasting & meal times', docStep: 8)),
  WizardStepDef('Diet rules', (_) => const PlaceholderStep(section: 'Diet rules', docStep: 9)),
  WizardStepDef('Rewards', (_) => const PlaceholderStep(section: 'Rewards', docStep: 10)),
  WizardStepDef('Motivation & check-ins', (_) => const PlaceholderStep(section: 'Motivation & check-ins', docStep: 11)),
  WizardStepDef('Review', (_) => const PlaceholderStep(section: 'Review', docStep: 12)),
];
