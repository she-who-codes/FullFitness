import 'package:flutter/material.dart';

enum NoticeTone { info, caution }

/// "Why we ask" (info) and plan-changing notices (caution, never red).
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.message,
    this.title,
    this.tone = NoticeTone.info,
  });

  final String? title;
  final String message;
  final NoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final caution = tone == NoticeTone.caution;
    final background = caution ? scheme.tertiaryContainer : scheme.surfaceContainer;
    final foreground = caution ? scheme.onTertiaryContainer : scheme.onSurface;

    return Semantics(
      liveRegion: caution,
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              caution ? Icons.health_and_safety_outlined : Icons.info_outline,
              size: 20,
              color: caution ? foreground : scheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(title!, style: text.titleSmall?.copyWith(color: foreground)),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    message,
                    style: text.bodySmall?.copyWith(
                      color: caution ? foreground : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
