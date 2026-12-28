import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../wizard_controller.dart';
import '../wizard_steps.dart';

/// App bar, progress bar and Back / Continue around the current page.
/// Continue stays disabled until the page's required answers are in.
class WizardShell extends ConsumerWidget {
  const WizardShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wizardProvider);
    final controller = ref.read(wizardProvider.notifier);
    final page = state.page;
    final canContinue = state.canContinue(ref.watch(clockProvider)());

    void back() {
      if (state.isFirst) {
        context.go('/welcome');
      } else {
        controller.back();
      }
    }

    final toReview = state.returningToReview && !state.isLast;

    void forward() {
      if (state.isLast) {
        context.go('/home');
      } else if (toReview) {
        controller.backToReview();
      } else {
        controller.next();
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.chevron_left),
          onPressed: back,
        ),
        centerTitle: true,
        title: Text('Step ${page.step} of $totalSteps'),
        actions: [
          TextButton(
            onPressed: () => context.go('/welcome'),
            child: const Text('Save & exit'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Semantics(
              label: 'Setup progress',
              value: '${(state.progress * 100).round()} percent',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(value: state.progress, minHeight: 4),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: KeyedSubtree(
                      key: ValueKey(state.pageIndex),
                      child: page.builder(context),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(onPressed: back, child: const Text('Back')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: canContinue ? forward : null,
                          child: Text(
                            state.isLast
                                ? 'Generate my plan'
                                : (toReview ? 'Back to review' : 'Continue'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
