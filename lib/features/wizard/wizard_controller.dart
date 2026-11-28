import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'wizard_answers.dart';
import 'wizard_steps.dart';

@immutable
class WizardState {
  const WizardState({this.stepIndex = 0, this.answers = const WizardAnswers()});

  final int stepIndex;
  final WizardAnswers answers;

  bool get isFirst => stepIndex == 0;
  bool get isLast => stepIndex == wizardSteps.length - 1;
  double get progress => (stepIndex + 1) / wizardSteps.length;

  WizardState copyWith({int? stepIndex, WizardAnswers? answers}) => WizardState(
        stepIndex: stepIndex ?? this.stepIndex,
        answers: answers ?? this.answers,
      );
}

class WizardController extends Notifier<WizardState> {
  @override
  WizardState build() => const WizardState();

  void start(SetupPath path) {
    state = WizardState(answers: state.answers.copyWith(path: path));
  }

  void next() {
    if (!state.isLast) state = state.copyWith(stepIndex: state.stepIndex + 1);
  }

  void back() {
    if (!state.isFirst) state = state.copyWith(stepIndex: state.stepIndex - 1);
  }

  void update(WizardAnswers Function(WizardAnswers current) change) {
    state = state.copyWith(answers: change(state.answers));
  }
}

final wizardProvider =
    NotifierProvider<WizardController, WizardState>(WizardController.new);
