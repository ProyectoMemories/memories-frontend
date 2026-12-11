import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/views/albums/album_dates_text.dart';

void main() {
  final cases = [
    (AlbumDates(DateTime(2026, 3, 12)), '12 mar 2026', '12 de marzo de 2026'),
    (
      AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
      '12–16 mar 2026',
      'del 12 al 16 de marzo de 2026',
    ),
    (
      AlbumDates(DateTime(2026, 2, 28), DateTime(2026, 3, 3)),
      '28 feb – 3 mar 2026',
      'del 28 de febrero al 3 de marzo de 2026',
    ),
    (
      AlbumDates(DateTime(2025, 12, 28), DateTime(2026, 1, 2)),
      '28 dic 2025 – 2 ene 2026',
      'del 28 de diciembre de 2025 al 2 de enero de 2026',
    ),
    (AlbumDates(DateTime(2026, 9, 1)), '1 sep 2026', '1 de septiembre de 2026'),
  ];

  for (final (dates, text, spoken) in cases) {
    test('$text', () {
      expect(albumDatesText(dates), text);
      expect(albumDatesSpoken(dates), spoken);
    });
  }
}
