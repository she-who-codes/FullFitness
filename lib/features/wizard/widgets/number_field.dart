import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A numeric text field that reports a parsed number (or null when empty).
class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.suffix,
    this.decimals = false,
  });

  final String label;
  final double? value;
  final String? suffix;
  final bool decimals;
  final ValueChanged<double?> onChanged;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final TextEditingController _controller =
      TextEditingController(text: _format(widget.value));

  String _format(double? value) {
    if (value == null) return '';
    if (!widget.decimals) return value.round().toString();
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.numberWithOptions(decimal: widget.decimals),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(widget.decimals ? r'[0-9.]' : r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        suffixText: widget.suffix,
        border: const OutlineInputBorder(),
      ),
      onChanged: (text) => widget.onChanged(double.tryParse(text)),
    );
  }
}
