import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/view_models/albums/text_length.dart';

void main() {
  test('textLength no cuenta los espacios de los bordes', () {
    expect(textLength('  hola \n'), 4);
    expect(textLength('   '), 0);
  });

  test('textLength cuenta un emoji compuesto como la base', () {
    // 👨‍👩‍👧: tres personas y dos uniones, cinco puntos de código.
    expect(textLength('👨‍👩‍👧'), 5);
    expect(textLength('á'), 1);
  });

  test('isValidText: de 1 a 2000', () {
    expect(isValidText(''), isFalse);
    expect(isValidText('  '), isFalse);
    expect(isValidText('a'), isTrue);
    expect(isValidText('a' * 2000), isTrue);
    expect(isValidText('a' * 2001), isFalse);
    expect(isValidText('  ${'a' * 2000}  '), isTrue);
  });

  group('TextLengthFormatter', () {
    const formatter = TextLengthFormatter(5);
    TextEditingValue value(String text) => TextEditingValue(text: text);

    test('deja pasar hasta el tope', () {
      final result = formatter.formatEditUpdate(value('abcd'), value('abcde'));
      expect(result.text, 'abcde');
    });

    test('lo pegado de más se recorta a lo que cabe', () {
      final result = formatter.formatEditUpdate(
        value('abcd'),
        value('abcd👨‍👩‍👧'),
      );
      expect(result.text, 'abcd👨');
      expect(result.selection.baseOffset, result.text.length);
    });

    test('pegar de más en un campo vacío deja el tope', () {
      final result = formatter.formatEditUpdate(value(''), value('a' * 9));
      expect(result.text, 'aaaaa');
    });

    test('pegar en medio conserva lo de antes y lo de después', () {
      final old = const TextEditingValue(
        text: 'ab',
        selection: TextSelection.collapsed(offset: 1),
      );
      final result = formatter.formatEditUpdate(
        old,
        const TextEditingValue(text: 'axyzwb'),
      );
      expect(result.text, 'axyzb');
      expect(result.selection.baseOffset, 4);
    });

    test('pegar sobre una selección la reemplaza', () {
      final old = const TextEditingValue(
        text: 'abcd',
        selection: TextSelection(baseOffset: 1, extentOffset: 3),
      );
      final result = formatter.formatEditUpdate(
        old,
        const TextEditingValue(text: 'a123456d'),
      );
      expect(result.text, 'a123d');
    });

    test('los espacios de los bordes no cuentan', () {
      final result = formatter.formatEditUpdate(
        value('abcde'),
        value('abcde  '),
      );
      expect(result.text, 'abcde  ');
    });
  });
}
