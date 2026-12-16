import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/views/albums/photo_date_text.dart';

void main() {
  test('con día: "12 de marzo de 2026"', () {
    expect(photoDateText(const PhotoDate(2026, 3, 12)), '12 de marzo de 2026');
  });

  test('sin día: "marzo de 2026" (RN-81)', () {
    expect(photoDateText(const PhotoDate(2026, 3)), 'marzo de 2026');
  });

  test('la etiqueta va en mayúsculas', () {
    expect(photoDateLabel(const PhotoDate(2026, 3, 1)), '1 DE MARZO DE 2026');
    expect(photoDateLabel(const PhotoDate(2025, 12)), 'DICIEMBRE DE 2025');
  });
}
