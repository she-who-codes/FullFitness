import 'package:flutter/material.dart';

/// Type a word, press Enter or Add, and it becomes a removable chip.
class TagInput extends StatefulWidget {
  const TagInput({
    super.key,
    required this.label,
    required this.tags,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final List<String> tags;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final word = _controller.text.trim();
    _controller.clear();
    if (word.isEmpty) return;
    final exists = widget.tags.any((t) => t.toLowerCase() == word.toLowerCase());
    if (!exists) widget.onChanged([...widget.tags, word]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: 'Add',
              icon: const Icon(Icons.add),
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
        if (widget.tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in widget.tags)
                InputChip(
                  label: Text(tag),
                  onDeleted: () => widget.onChanged([...widget.tags]..remove(tag)),
                  deleteButtonTooltipMessage: 'Remove $tag',
                ),
            ],
          ),
        ],
      ],
    );
  }
}
