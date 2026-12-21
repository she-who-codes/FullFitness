import 'package:flutter/material.dart';

/// Pick one: a wrap of choice chips.
class SingleChoiceChips<T> extends StatelessWidget {
  const SingleChoiceChips({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(labelOf(option)),
            selected: option == selected,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }
}

/// Pick any, plus an exclusive "None" chip.
class MultiChoiceChips<T> extends StatelessWidget {
  const MultiChoiceChips({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.noneSelected,
    required this.onChanged,
    this.noneLabel = 'None',
  });

  final List<T> options;
  final String Function(T option) labelOf;
  final Set<T> selected;
  final bool noneSelected;
  final String noneLabel;

  /// Called with the new selection and whether "None" is now picked.
  final void Function(Set<T> selected, bool none) onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(labelOf(option)),
            selected: selected.contains(option),
            onSelected: (on) {
              final next = {...selected};
              on ? next.add(option) : next.remove(option);
              onChanged(next, false);
            },
          ),
        FilterChip(
          label: Text(noneLabel),
          selected: noneSelected,
          onSelected: (on) => onChanged(<T>{}, on),
        ),
      ],
    );
  }
}

/// A copy of [set] with [value] added or removed.
Set<T> toggled<T>(Set<T> set, T value, bool on) =>
    on ? {...set, value} : ({...set}..remove(value));
