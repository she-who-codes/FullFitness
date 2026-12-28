import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;

import 'plan_schedule.dart' show Weekday;

const Object _unset = Object();

/// Design doc 11.1. [preview] is a sample message in that voice.
enum CoachStyle {
  cheerleader('Cheerleader', 'Warm and upbeat',
      "You showed up today, and that's huge! Two workouts down this week. Let's go!"),
  coach('Coach', 'Direct and clear',
      'Workout 2 of 3 is today: 30 minutes, lower body. Start by 6 pm to stay on track.'),
  friend('Friend', 'Casual and funny',
      "Okay, leg day. I know. But future you is going to love stairs. 30 minutes, let's do this."),
  toughLove('Tough love', 'Firm, never shaming',
      'You said this mattered. 30 minutes today. No guilt about yesterday: just start.'),
  calm('Calm', 'Mindful and low-pressure',
      "There's a 30-minute session waiting whenever you're ready. Take a breath and begin.");

  const CoachStyle(this.label, this.detail, this.preview);
  final String label;
  final String detail;
  final String preview;

  /// Tough love is not offered in Gentle mode.
  bool get gentleOk => this != toughLove;
}

/// Design doc 11.2 — the person ranks their top 3.
enum Motivation {
  progress('Seeing progress'),
  accountability('Being held accountable'),
  competing('Competing'),
  health('Health'),
  looks('How I look'),
  family('Family'),
  confidence('Confidence'),
  learning('Learning how things work');

  const Motivation(this.label);
  final String label;

  bool get gentleOk => this != looks;
}

/// Design doc 11.3.
enum Motivator {
  dailyQuote('Daily quote'),
  why('Reminders of my "why"'),
  snapshots('Progress snapshots'),
  scienceTips('Quick science tips'),
  challenges('Weekly challenges'),
  beforeAfter('Before/after comparisons'),
  partner('Accountability partner');

  const Motivator(this.label);
  final String label;

  bool get gentleOk => this != beforeAfter;
}

/// Design doc 11.4.
enum CheckInWhen {
  morning("Morning (today's plan)"),
  evening('Evening (how it went)'),
  both('Both');

  const CheckInWhen(this.label);
  final String label;

  bool get hasMorning => this != evening;
  bool get hasEvening => this != morning;
}

/// Design doc 11.5.
enum CheckInItem {
  mood('Energy and mood (1–5)'),
  sleep('Sleep'),
  workout('Workout done'),
  mealsOnPlan('Meals on plan'),
  water('Water'),
  soreness('Soreness'),
  hunger('Hunger');

  const CheckInItem(this.label);
  final String label;
}

/// Design doc 11.6.
enum WeighIn {
  daily('Daily (shown as a weekly average)'),
  weekly('Weekly'),
  everyTwoWeeks('Every 2 weeks'),
  never('Never');

  const WeighIn(this.label);
  final String label;

  /// Gentle mode keeps weigh-ins off by default and never offers daily.
  bool get gentleOk => this != daily;
}

/// Design doc 11.7.
enum ReminderLevel {
  minimal('Minimal'),
  normal('Normal'),
  frequent('Frequent');

  const ReminderLevel(this.label);
  final String label;
}

/// Design doc 11.8.
enum MissedDayHelp {
  nudge('A gentle nudge'),
  easierTomorrow('Make tomorrow easier'),
  straight('Tell it to me straight');

  const MissedDayHelp(this.label);
  final String label;
}

/// Step 11 answers.
@immutable
class CoachingPrefs {
  const CoachingPrefs({
    this.style,
    this.motivations = const [],
    this.motivators = const {},
    this.checkInWhen,
    this.morningTime,
    this.eveningTime,
    this.checkInItems,
    this.weighIn,
    this.reminders,
    this.quietStart,
    this.quietEnd,
    this.missedDay,
    this.reviewDay,
    this.partnerContact = '',
    this.skipPartner = false,
  });

  static const maxMotivations = 3;

  final CoachStyle? style;

  /// Ranked, most important first, at most [maxMotivations].
  final List<Motivation> motivations;
  final Set<Motivator> motivators;
  final CheckInWhen? checkInWhen;
  final TimeOfDay? morningTime;
  final TimeOfDay? eveningTime;

  /// Null until changed; every item is on by default.
  final Set<CheckInItem>? checkInItems;
  final WeighIn? weighIn;
  final ReminderLevel? reminders;
  final TimeOfDay? quietStart;
  final TimeOfDay? quietEnd;
  final MissedDayHelp? missedDay;

  /// Null means Sunday.
  final Weekday? reviewDay;
  final String partnerContact;
  final bool skipPartner;

  Weekday get effectiveReviewDay => reviewDay ?? Weekday.sun;

  /// Tapping a motivation adds it to the end of the ranking, or takes it
  /// out (the rest move up). Past three, the tap is ignored.
  CoachingPrefs toggleMotivation(Motivation m) {
    if (motivations.contains(m)) {
      return copyWith(motivations: [...motivations]..remove(m));
    }
    if (motivations.length >= maxMotivations) return this;
    return copyWith(motivations: [...motivations, m]);
  }

  CoachStyle? effectiveStyle({required bool gentleMode}) =>
      gentleMode && style == CoachStyle.toughLove ? CoachStyle.coach : style;

  /// Gentle mode drops "meals on plan" from the check-in, like rewards do.
  Set<CheckInItem> effectiveCheckInItems({required bool gentleMode}) {
    final chosen = checkInItems ?? CheckInItem.values.toSet();
    return gentleMode ? ({...chosen}..remove(CheckInItem.mealsOnPlan)) : chosen;
  }

  /// Gentle mode: Never by default, and never daily.
  WeighIn effectiveWeighIn({required bool gentleMode}) {
    if (!gentleMode) return weighIn ?? WeighIn.weekly;
    final chosen = weighIn ?? WeighIn.never;
    return chosen.gentleOk ? chosen : WeighIn.weekly;
  }

  List<Motivation> effectiveMotivations({required bool gentleMode}) =>
      gentleMode ? motivations.where((m) => m.gentleOk).toList() : motivations;

  Set<Motivator> effectiveMotivators({required bool gentleMode}) =>
      gentleMode ? motivators.where((m) => m.gentleOk).toSet() : motivators;

  CoachingPrefs copyWith({
    Object? style = _unset,
    List<Motivation>? motivations,
    Set<Motivator>? motivators,
    Object? checkInWhen = _unset,
    Object? morningTime = _unset,
    Object? eveningTime = _unset,
    Object? checkInItems = _unset,
    Object? weighIn = _unset,
    Object? reminders = _unset,
    Object? quietStart = _unset,
    Object? quietEnd = _unset,
    Object? missedDay = _unset,
    Object? reviewDay = _unset,
    String? partnerContact,
    bool? skipPartner,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;
    return CoachingPrefs(
      style: pick(style, this.style),
      motivations: motivations ?? this.motivations,
      motivators: motivators ?? this.motivators,
      checkInWhen: pick(checkInWhen, this.checkInWhen),
      morningTime: pick(morningTime, this.morningTime),
      eveningTime: pick(eveningTime, this.eveningTime),
      checkInItems: pick(checkInItems, this.checkInItems),
      weighIn: pick(weighIn, this.weighIn),
      reminders: pick(reminders, this.reminders),
      quietStart: pick(quietStart, this.quietStart),
      quietEnd: pick(quietEnd, this.quietEnd),
      missedDay: pick(missedDay, this.missedDay),
      reviewDay: pick(reviewDay, this.reviewDay),
      partnerContact: partnerContact ?? this.partnerContact,
      skipPartner: skipPartner ?? this.skipPartner,
    );
  }
}
