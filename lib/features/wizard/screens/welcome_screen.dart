import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/choice_card.dart';
import '../wizard_answers.dart';
import '../wizard_controller.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  SetupPath _path = SetupPath.full;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.monitor_heart_outlined, size: 20, color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 10),
                      Text('FullFitness', style: text.titleMedium),
                    ],
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Let's build a plan you'll actually stick with.",
                            style: text.headlineLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Answer a few questions about you, your schedule and how you '
                            "like to eat. We'll turn it into daily workouts, meals and check-ins.",
                            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 28),
                          ChoiceCard(
                            label: 'Full setup',
                            badge: 'Recommended',
                            subtitle: '12 short steps · about 10 minutes. Gives you the most personal plan.',
                            selected: _path == SetupPath.full,
                            onTap: () => setState(() => _path = SetupPath.full),
                          ),
                          const SizedBox(height: 12),
                          ChoiceCard(
                            label: 'Quick start',
                            subtitle: '5 questions · about 2 minutes. We fill in the rest with safe '
                                'defaults, and you can finish anytime from Settings.',
                            selected: _path == SetupPath.quick,
                            onTap: () => setState(() => _path = SetupPath.quick),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      ref.read(wizardProvider.notifier).start(_path);
                      context.go('/setup');
                    },
                    child: Text(_path == SetupPath.full ? 'Start full setup' : 'Start quick setup'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {},
                    child: const Text('I already have an account'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "FullFitness isn't medical advice. Check with your doctor before "
                    'starting a new program.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
