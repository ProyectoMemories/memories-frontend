import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/views/albums/photo_date_text.dart';

void main() {
  test('con día: "12 de marzo de 2026"', () {
    expect(photoDateText(const PhotoDate(2026, 3, 12)), '12 de marzo de 2026');
  });

  test('sin día: "marzo de 2026" (RN-85)', () {
    expect(photoDateText(const PhotoDate(2026, 3)), 'marzo de 2026');
  });

  test('solo el año: "2024" (RN-85)', () {
    expect(photoDateText(const PhotoDate(2024)), '2024');
    expect(photoDateLabel(const PhotoDate(2024)), '2024');
  });

  test('la etiqueta va en mayúsculas', () {
    expect(photoDateLabel(const PhotoDate(2026, 3, 1)), '1 DE MARZO DE 2026');
    expect(photoDateLabel(const PhotoDate(2025, 12)), 'DICIEMBRE DE 2025');
  });

  test('para el lector de pantalla, "del" solo si hay día', () {
    expect(
      photoSpokenLabel(const PhotoDate(2026, 3, 12)),
      'Foto del 12 de marzo de 2026',
    );
    expect(photoSpokenLabel(const PhotoDate(2026, 3)), 'Foto de marzo de 2026');
    expect(photoSpokenLabel(const PhotoDate(2024)), 'Foto de 2024');
  });
}
