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

    test('rechaza lo que pasa del tope y deja lo que había', () {
      final result = formatter.formatEditUpdate(
        value('abcd'),
        value('abcd👨‍👩‍👧'),
      );
      expect(result.text, 'abcd');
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
