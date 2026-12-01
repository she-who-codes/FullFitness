import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/chip_choices.dart';
import '../widgets/notice_card.dart';
import '../widgets/question.dart';
import '../widgets/step_header.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

/// Step 2, page 3 — pregnancy, medication, relationship with food (2.5–2.7).
class HealthMorePage extends ConsumerWidget {
  const HealthMorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final health = answers.health;
    final controller = ref.read(wizardProvider.notifier);
    final showPregnancy = answers.aboutYou.sex != CalorieSex.male;
    final gentle = health.eatingHistory == YesNoPrefer.yes ||
        health.eatingHistory == YesNoPrefer.preferNot;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeader(
          section: 'Health & safety',
          title: 'Last few questions',
          supporting: 'These help us keep food and fasting advice safe for you.',
        ),
        if (showPregnancy) ...[
          Question(
            label: 'Are you pregnant, postpartum (under 12 months) or breastfeeding?',
            child: SingleChoiceChips<PregnancyStatus>(
              options: PregnancyStatus.values,
              labelOf: (p) => p.label,
              selected: health.pregnancy,
              onSelected: (p) => controller.updateHealth((h) => h.copyWith(pregnancy: p)),
            ),
          ),
          if (health.pregnancy == PregnancyStatus.preferNot)
            const NoticeCard(
              tone: NoticeTone.caution,
              message: "That's fine. To be safe, your plan will use pregnancy-safe exercises "
                  'and skip calorie cutting and fasting. You can change this answer in '
                  'Settings anytime.',
            )
          else if (health.pregnancy?.changesPlan ?? false)
            const NoticeCard(
              tone: NoticeTone.caution,
              message: 'Your plan will use pregnancy- and postpartum-safe exercises, with no '
                  'calorie cutting or fasting. Check with your doctor before you start.',
            ),
        ],
        Question(
          label: 'Do you take medication that affects appetite, blood sugar or heart rate?',
          child: SingleChoiceChips<YesNoUnsure>(
            options: YesNoUnsure.values,
            labelOf: (o) => o.label,
            selected: health.medication,
            onSelected: (o) => controller.updateHealth((h) => h.copyWith(medication: o)),
          ),
        ),
        Question(
          label: 'Have you ever struggled with restrictive eating, binge eating or purging?',
          help: 'Why we ask: so your plan never pushes numbers or rules that could make things harder.',
          child: SingleChoiceChips<YesNoPrefer>(
            options: YesNoPrefer.values,
            labelOf: (o) => o.label,
            selected: health.eatingHistory,
            onSelected: (o) => controller.updateHealth((h) => h.copyWith(eatingHistory: o)),
          ),
        ),
        if (gentle)
          const NoticeCard(
            title: "Thanks for telling us. We'll use Gentle mode",
            message: 'Your plan will skip calorie and macro numbers, weigh-ins and fasting, '
                'and focus on regular, balanced meals. You can change this in Settings. '
                'If you would like support, the National Alliance for Eating Disorders '
                'has a free helpline: allianceforeatingdisorders.com.',
          ),
      ],
    );
  }
}
