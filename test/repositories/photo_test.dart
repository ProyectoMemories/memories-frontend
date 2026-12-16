import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';

void main() {
  final now = DateTime(2026, 12, 15);

  group('PhotoDate.isFuture', () {
    test('hoy, un día pasado o un año pasado no son futuro', () {
      expect(const PhotoDate(2026, 12, 15).isFuture(now), isFalse);
      expect(const PhotoDate(2026, 12, 1).isFuture(now), isFalse);
      expect(const PhotoDate(2025, 12, 31).isFuture(now), isFalse);
    });

    test('mañana, el mes que viene o el año que viene sí', () {
      expect(const PhotoDate(2026, 12, 16).isFuture(now), isTrue);
      expect(const PhotoDate(2027, 1).isFuture(now), isTrue);
      expect(const PhotoDate(2027, 1, 1).isFuture(now), isTrue);
    });

    test('sin día, el mes actual no es futuro', () {
      expect(const PhotoDate(2026, 12).isFuture(now), isFalse);
    });

    test('un mes futuro del año actual sí lo es', () {
      expect(const PhotoDate(2026, 6).isFuture(DateTime(2026, 5, 31)), isTrue);
    });
  });
}
