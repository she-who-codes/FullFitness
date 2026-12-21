import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../meals/meal.dart';
import '../meals/meal_repository.dart';
import '../wizard/wizard_controller.dart';

/// Placeholder "Today" screen: shows the meals that fit the person's level.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(wizardProvider.select((s) => s.answers));
    final level = answers.comfortLevel;
    final food = answers.food;
    final meals = ref.watch(mealsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: meals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Could not load meals: $error')),
        data: (all) {
          final fits = mealsFor(
            all,
            level: level,
            maxSteps: food.effectiveStepCap(level).max,
            maxMinutes: food.effectiveTimeCap(level).max,
            allergens: food.allergenTerms,
          );
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Meals for your level: ${level.label}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final meal in fits) ...[
                _MealCard(meal: meal),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget tag(String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: text.labelMedium?.copyWith(color: scheme.onSecondaryContainer),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              tag('${meal.steps} steps'),
              tag('${meal.minutes} min'),
              tag(meal.tools),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${meal.calories} cal · ${meal.protein} g protein',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
