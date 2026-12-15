import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palm_treeal_sdk/app/formatters/sanitizing_formatter.dart';
import 'package:palm_treeal_sdk/core/validation/input_rules.dart';

void main() {
  const formatter = SanitizingFormatter(InputRules.filterName);

  TextEditingValue edit(String text, [int? caret]) =>
      formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: caret ?? text.length),
        ),
      );

  test('remove caracteres inválidos', () {
    expect(edit('Ana.').text, 'Ana');
  });

  test('mantém o cursor depois do trecho já digitado', () {
    final value = edit('Ana!Maria', 4);

    expect(value.text, 'AnaMaria');
    expect(value.selection.baseOffset, 3);
  });

  test('aceita seleção inválida', () {
    final value = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'Ana1'),
    );

    expect(value.text, 'Ana');
    expect(value.selection.baseOffset, 3);
  });

  test('formata o telefone mantendo o cursor no fim', () {
    const phone = SanitizingFormatter(InputRules.formatPhone);

    final value = phone.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '43996',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );

    expect(value.text, '+55 43 996');
    expect(value.selection.baseOffset, 10);
  });
}
