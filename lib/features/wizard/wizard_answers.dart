import 'package:flutter/foundation.dart';

import '../meals/comfort_level.dart';
import 'models/about_you.dart';
import 'models/health_safety.dart';

export 'models/about_you.dart';
export 'models/health_safety.dart';

enum SetupPath { full, quick }

enum MainGoal {
  loseFat('Lose fat'),
  buildMuscle('Build muscle'),
  recomp('Lose fat and build muscle'),
  getStronger('Get stronger'),
  endurance('Improve cardio and endurance'),
  mobility('Improve mobility and flexibility'),
  health('More energy and general health'),
  event('Train for an event');

  const MainGoal(this.label);
  final String label;
}

/// Everything the wizard has collected so far. Steps not built yet will add
/// their own fields here as they are implemented.
@immutable
class WizardAnswers {
  const WizardAnswers({
    this.path = SetupPath.full,
    this.aboutYou = const AboutYou(),
    this.health = const HealthSafety(),
    this.mainGoal,
    this.comfortExampleIds = const {},
  });

  final SetupPath path;

  /// Step 1.
  final AboutYou aboutYou;

  /// Step 2.
  final HealthSafety health;

  /// Step 3.1.
  final MainGoal? mainGoal;

  /// Step 7.7: ids of [comfortExamples] the person would happily make.
  final Set<String> comfortExampleIds;

  ComfortLevel get comfortLevel => ComfortLevel.fromPicked(
        comfortExamples.where((e) => comfortExampleIds.contains(e.id)),
      );

  WizardAnswers copyWith({
    SetupPath? path,
    AboutYou? aboutYou,
    HealthSafety? health,
    MainGoal? mainGoal,
    Set<String>? comfortExampleIds,
  }) {
    return WizardAnswers(
      path: path ?? this.path,
      aboutYou: aboutYou ?? this.aboutYou,
      health: health ?? this.health,
      mainGoal: mainGoal ?? this.mainGoal,
      comfortExampleIds: comfortExampleIds ?? this.comfortExampleIds,
    );
  }
}
