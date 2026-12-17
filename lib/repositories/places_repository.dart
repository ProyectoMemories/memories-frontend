import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'api_client.dart';
import 'api_error.dart';
import 'place.dart';

export 'place.dart';

/// Único punto de la app que usa el buscador de lugares (HU-23, D99). La API
/// le pregunta a OpenStreetMap; la app nunca habla con Nominatim.
class PlacesRepository {
  PlacesRepository({required api.MemoriesApi client})
    : _places = client.getPlacesApi();

  final api.PlacesApi _places;

  /// Hasta 5 lugares para el texto buscado (2 a 100 letras).
  Future<List<Place>> search(String query) async {
    final body = await readApi(
      () => _places.searchPlacesApiV1PlacesGet(q: query),
    );
    return [for (final item in body.items) _toPlace(item)];
  }

  /// El lugar del punto tocado en el mapa; null si ahí no hay nada con
  /// nombre (404 `place_not_found`, P2 del backend).
  Future<Place?> reverse(double latitude, double longitude) async {
    try {
      return _toPlace(
        await readApi(
          () => _places.reversePlaceApiV1PlacesReverseGet(
            lat: latitude,
            lon: longitude,
          ),
        ),
      );
    } on ApiError catch (error) {
      if (error.code == ApiErrorCode.placeNotFound) return null;
      rethrow;
    }
  }

  static Place _toPlace(api.PlaceResponse body) => Place(
    name: body.name,
    detail: body.detail,
    latitude: body.latitude.toDouble(),
    longitude: body.longitude.toDouble(),
  );
}

final placesRepositoryProvider = Provider<PlacesRepository>(
  (ref) => PlacesRepository(client: ref.watch(memoriesApiProvider)),
);
