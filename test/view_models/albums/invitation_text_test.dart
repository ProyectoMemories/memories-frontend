import 'package:flutter_test/flutter_test.dart';
import 'package:memories/view_models/albums/invitation_text.dart';

void main() {
  final now = DateTime.utc(2026, 12, 11, 10);

  test('horas que faltan, redondeadas hacia abajo', () {
    final soon = now.add(const Duration(hours: 18, minutes: 40));
    expect(expiresInText(soon, now), 'Vence en 18 h');
    expect(expiresInSpokenText(soon, now), 'Vence en 18 horas');
  });

  test('menos de una hora', () {
    final soon = now.add(const Duration(minutes: 59));
    expect(expiresInText(soon, now), 'Vence en menos de 1 h');
    expect(expiresInSpokenText(soon, now), 'Vence en menos de 1 hora');
  });

  test('vencida', () {
    expect(expiresInText(now, now), 'Venció');
  });
}
