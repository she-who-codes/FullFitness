import 'package:flutter/material.dart';

import '../widgets/step_header.dart';

/// Stand-in for steps that are designed but not built yet.
class PlaceholderStep extends StatelessWidget {
  const PlaceholderStep({super.key, required this.section, required this.docStep});

  final String section;
  final int docStep;

  @override
  Widget build(BuildContext context) {
    return StepHeader(
      section: section,
      title: 'Coming soon',
      supporting: 'Questions for this step are in the design doc, Step $docStep.',
    );
  }
}
