import 'package:flutter/services.dart';

class SanitizingFormatter extends TextInputFormatter {
  const new(this.sanitize);

  final String Function(String value) sanitize;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = sanitize(newValue.text);
    final caret = newValue.selection.isValid
        ? newValue.selection.end.clamp(0, newValue.text.length)
        : newValue.text.length;
    final offset = sanitize(newValue.text.substring(0, caret)).length
        .clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
