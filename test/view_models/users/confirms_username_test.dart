import 'package:flutter_test/flutter_test.dart';
import 'package:memories/view_models/users/account_action_view_model.dart';

void main() {
  test(
    'acepta el usuario con o sin @, sin importar mayúsculas ni espacios',
    () {
      for (final typed in ['ana.paz', '@ana.paz', '  ANA.Paz ', '@Ana.Paz']) {
        expect(confirmsUsername(typed, 'ana.paz'), isTrue, reason: typed);
      }
    },
  );

  test('rechaza lo que no es exactamente el usuario', () {
    for (final typed in ['', 'ana', 'ana.paz2', '@@ana.paz', 'ana paz']) {
      expect(confirmsUsername(typed, 'ana.paz'), isFalse, reason: typed);
    }
  });
}
