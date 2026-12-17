// Doble del buscador de lugares compartido por los tests (sin `main`).
import 'package:memories/repositories/places_repository.dart';

const machuPicchu = Place(
  name: 'Machu Picchu',
  detail: 'Aguas Calientes, Cusco, Perú',
  latitude: -13.163141,
  longitude: -72.544963,
);

const plazaDeArmas = Place(
  name: 'Plaza de Armas',
  detail: 'Cusco, Perú',
  latitude: -13.516667,
  longitude: -71.978611,
);

class FakePlacesRepository implements PlacesRepository {
  Future<List<Place>> Function(String query) onSearch = (_) async => const [
    machuPicchu,
    plazaDeArmas,
  ];
  Future<Place?> Function(double latitude, double longitude) onReverse = (
    _,
    _,
  ) async => machuPicchu;

  final List<String> searches = [];
  final List<(double, double)> reverses = [];

  @override
  Future<List<Place>> search(String query) {
    searches.add(query);
    return onSearch(query);
  }

  @override
  Future<Place?> reverse(double latitude, double longitude) {
    reverses.add((latitude, longitude));
    return onReverse(latitude, longitude);
  }
}
