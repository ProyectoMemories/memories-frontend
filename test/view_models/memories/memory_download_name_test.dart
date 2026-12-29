import 'package:flutter_test/flutter_test.dart';
import 'package:memories/view_models/memories/memory_download_name.dart';

void main() {
  test('un collage lleva solo el título', () {
    expect(memoryDownloadName('Llegada a Cusco', 1, 1), 'Llegada a Cusco.jpg');
  });

  test('un libro lleva el número de página con dos cifras', () {
    expect(memoryDownloadName('Viaje', 3, 12), 'Viaje-03.jpg');
    expect(memoryDownloadName('Viaje', 12, 12), 'Viaje-12.jpg');
  });

  test('quita los símbolos que no sirven en un archivo', () {
    expect(
      memoryDownloadName('Cumple: "Ana" / 2026?', 1, 2),
      'Cumple Ana 2026-01.jpg',
    );
    expect(memoryDownloadName('Fin...', 1, 1), 'Fin.jpg');
  });

  test('si no queda nada del título, "recuerdo"', () {
    expect(memoryDownloadName(' /// ', 2, 4), 'recuerdo-02.jpg');
  });
}
