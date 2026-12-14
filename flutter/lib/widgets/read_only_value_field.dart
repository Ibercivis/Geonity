import 'package:flutter/material.dart';

/// Picker-backed fields retain one controller and release it on leaving the
/// form. The displayed value follows the form model after date/QR selection.
class ReadOnlyValueField extends StatefulWidget {
  final String value;
  final InputDecoration decoration;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  const ReadOnlyValueField({
    super.key,
    required this.value,
    required this.decoration,
    this.onTap,
    this.validator,
  });
  @override
  State<ReadOnlyValueField> createState() => _ReadOnlyValueFieldState();
}

class _ReadOnlyValueFieldState extends State<ReadOnlyValueField> {
  late final _controller = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(covariant ReadOnlyValueField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      // A controller notification also notifies the ancestor Form. Defer it
      // until that Form has finished building, and always apply the latest value.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.text != widget.value)
          _controller.text = widget.value;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    readOnly: true,
    controller: _controller,
    decoration: widget.decoration,
    onTap: widget.onTap,
    validator: widget.validator,
  );
}
