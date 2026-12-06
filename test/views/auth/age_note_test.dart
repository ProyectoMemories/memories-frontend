import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/auth/register_view.dart' show ageNote;

void main() {
  test('con 14 o más dice la edad', () {
    expect(ageNote((age: 26, underage: false)), (
      text: 'Tienes 26 años.',
      warning: false,
    ));
  });

  test('un año va en singular', () {
    expect(ageNote((age: 1, underage: true)).text, contains('1 año.'));
  });

  test('con menos de 14 avisa sin bloquear', () {
    expect(ageNote((age: 10, underage: true)), (
      text:
          'Con esta fecha tendrías 10 años. Memories es para personas de 14 '
          'años o más.',
      warning: true,
    ));
  });
}
