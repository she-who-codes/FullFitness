import 'package:flutter/material.dart';

/// Section label, question headline and optional supporting line.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.section,
    required this.title,
    this.supporting,
  });

  final String section;
  final String title;
  final String? supporting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: theme.textTheme.headlineMedium),
        if (supporting != null) ...[
          const SizedBox(height: 8),
          Text(
            supporting!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
