import 'package:flutter/material.dart';

/// One question: its label, an optional help line, then the answer control.
class Question extends StatelessWidget {
  const Question({
    super.key,
    required this.label,
    required this.child,
    this.help,
    this.optional = false,
  });

  final String label;
  final String? help;
  final bool optional;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              children: [
                if (optional)
                  TextSpan(
                    text: '  Optional',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            style: theme.textTheme.titleMedium,
          ),
          if (help != null) ...[
            const SizedBox(height: 4),
            Text(
              help!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
