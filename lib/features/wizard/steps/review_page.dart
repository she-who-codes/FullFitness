import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../review/review_checks.dart';
import '../../review/review_summary.dart';
import '../widgets/notice_card.dart';
import '../widgets/step_header.dart';
import '../wizard_controller.dart';

/// Step 12 — what still needs fixing, what's good to know, and a summary
/// card per step with Edit. "Generate my plan" is the shell's button.
class ReviewPage extends ConsumerWidget {
  const ReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final controller = ref.read(wizardProvider.notifier);
    final today = ref.watch(clockProvider)();
    final issues = reviewIssues(answers, today);
    final toFix = issues.where((i) => i.tone == IssueTone.fix).toList();
    final toKnow = issues.where((i) => i.tone == IssueTone.info).toList();
    final summaries = stepSummaries(answers, today);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget issueCard(ReviewIssue issue) {
      final caution = issue.tone == IssueTone.fix;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeCard(
            tone: caution ? NoticeTone.caution : NoticeTone.info,
            message: issue.message,
          ),
          if (issue.fix != null || issue.editStep != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  if (issue.fix != null)
                    FilledButton.tonal(
                      onPressed: () => controller.update(issue.fix!),
                      child: Text(issue.fixLabel ?? 'Fix it'),
                    ),
                  if (issue.editStep != null)
                    TextButton(
                      onPressed: () => controller.editStep(issue.editStep!),
                      child: Text('Go to step ${issue.editStep}'),
                    ),
                ],
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeader(
          section: 'Review',
          title: toFix.isEmpty ? 'Ready to build your plan' : 'Almost ready',
          supporting: 'Check everything over. Tap any card to change it.',
        ),
        if (toFix.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Before you start', style: text.titleMedium),
          for (final issue in toFix) issueCard(issue),
        ],
        if (toKnow.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Good to know', style: text.titleMedium),
          for (final issue in toKnow) issueCard(issue),
        ],
        const SizedBox(height: 20),
        Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, s) in summaries.indexed) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                ListTile(
                  title: Text(
                    s.title,
                    style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  subtitle: Text(s.lines, style: text.bodyLarge),
                  trailing: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
                  onTap: () => controller.editStep(s.step),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
