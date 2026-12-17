import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/place.dart';

Place place(String name, String detail) =>
    Place(name: name, detail: detail, latitude: -13.16, longitude: -72.54);

void main() {
  group('Place.toLocation (P2)', () {
    test('con localidad, región y país guarda el nombre y la región', () {
      final location = place(
        'Machu Picchu',
        'Aguas Calientes, Cusco, Perú',
      ).toLocation();
      expect(location.name, 'Machu Picchu, Cusco');
      expect(location.latitude, -13.16);
      expect(location.longitude, -72.54);
    });

    test('con región y país, la región', () {
      expect(
        place('Plaza de Armas', 'Cusco, Perú').toLocation().name,
        'Plaza de Armas, Cusco',
      );
    });

    test('con un solo tramo, ese', () {
      expect(place('Lima', 'Perú').toLocation().name, 'Lima, Perú');
    });

    test('sin detalle, solo el nombre', () {
      expect(place('Atlántico', '').toLocation().name, 'Atlántico');
      expect(place('Atlántico', ' , ').toLocation().name, 'Atlántico');
    });

    test('no repite el nombre si la región se llama igual', () {
      expect(place('Cusco', 'Cusco, Perú').toLocation().name, 'Cusco');
    });

    test('corta a 150 sin partir un emoji', () {
      final long = '${'a' * 147}🏔️ largo';
      final name = place(long, '').toLocation().name;
      expect(name.runes.length, lessThanOrEqualTo(Place.maxNameLength));
      expect(name.startsWith('a' * 147), isTrue);
      expect(name.contains('�'), isFalse);
    });
  });
}
