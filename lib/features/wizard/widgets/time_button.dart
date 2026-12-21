import 'package:flutter/material.dart';

/// An outlined button that shows a time and opens the time picker.
class TimeButton extends StatelessWidget {
  const TimeButton({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.initial = const TimeOfDay(hour: 7, minute: 0),
  });

  final String label;
  final TimeOfDay? value;
  final TimeOfDay initial;
  final ValueChanged<TimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = value == null ? label : '$label · ${value!.format(context)}';
    return OutlinedButton.icon(
      icon: const Icon(Icons.schedule),
      label: Text(shown),
      onPressed: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: value ?? initial,
          helpText: label,
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}
