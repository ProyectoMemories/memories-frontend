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

    test('sin mes, el año actual no es futuro y el siguiente sí', () {
      expect(const PhotoDate(2026).isFuture(now), isFalse);
      expect(const PhotoDate(2027).isFuture(now), isTrue);
    });

    test('un mes futuro del año actual sí lo es', () {
      expect(const PhotoDate(2026, 6).isFuture(DateTime(2026, 5, 31)), isTrue);
    });
  });

  group('PhotoChanges', () {
    test('vacío si no cambia la fecha ni el lugar', () {
      expect(const PhotoChanges().isEmpty, isTrue);
      expect(const PhotoChanges(date: PhotoDate(2026, 3)).isEmpty, isFalse);
      // Quitar el lugar también es un cambio.
      expect(const PhotoChanges(locationChanged: true).isEmpty, isFalse);
    });
  });

  test('withDetails cambia la fecha y el lugar y deja lo demás', () {
    final photo = Photo(
      id: 'f1',
      takenOn: const PhotoDate(2026, 3),
      width: 10,
      height: 20,
      uploadedBy: null,
      createdAt: DateTime.utc(2026),
      location: const PhotoLocation('Cusco', -13.5, -71.9),
    );
    final edited = photo.withDetails(const PhotoDate(2025, 1, 2), null);
    expect(edited.id, 'f1');
    expect(edited.width, 10);
    expect(edited.takenOn, const PhotoDate(2025, 1, 2));
    expect(edited.location, isNull);
  });
}
