import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/places_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const machuPicchu = {
  'name': 'Machu Picchu',
  'detail': 'Aguas Calientes, Cusco, Perú',
  'latitude': -13.163141,
  'longitude': -72.544963,
};

void main() {
  late FakeHttpAdapter adapter;

  PlacesRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return PlacesRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter(
      (_) async => jsonReply(200, {
        'items': [machuPicchu],
      }),
    ),
  );

  group('search', () {
    test('pide la búsqueda y traduce cada lugar', () async {
      final places = await buildRepository().search('machu picchu');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/places');
      expect(request.queryParameters, {'q': 'machu picchu'});
      final place = places.single;
      expect(place.name, 'Machu Picchu');
      expect(place.detail, 'Aguas Calientes, Cusco, Perú');
      expect(place.latitude, -13.163141);
      expect(place.longitude, -72.544963);
    });

    test('pasa el 429 con su espera', () async {
      adapter.handler = (_) async =>
          apiError(429, 'too_many_place_searches', {'Retry-After': '30'});

      await expectLater(
        buildRepository().search('cusco'),
        throwsA(
          isA<ApiError>()
              .having((e) => e.code, 'code', ApiErrorCode.tooManyPlaceSearches)
              .having((e) => e.retryAfter, 'retryAfter', Duration(seconds: 30)),
        ),
      );
    });

    test('el 503 place_search_unavailable llega como error de red', () async {
      adapter.handler = (_) async => apiError(503, 'place_search_unavailable');

      await expectLater(
        buildRepository().search('cusco'),
        throwsApiError(ApiErrorCode.network),
      );
    });
  });

  group('reverse', () {
    test('pide el punto y devuelve el lugar', () async {
      adapter.handler = (_) async => jsonReply(200, machuPicchu);

      final place = await buildRepository().reverse(-13.16, -72.54);

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/places/reverse');
      expect(request.queryParameters, {'lat': -13.16, 'lon': -72.54});
      expect(place?.name, 'Machu Picchu');
    });

    test('sin nada con nombre (404 place_not_found) es null', () async {
      adapter.handler = (_) async => apiError(404, 'place_not_found');

      expect(await buildRepository().reverse(0, 0), isNull);
    });

    test('otro error se pasa', () async {
      adapter.handler = (_) async => apiError(429, 'too_many_place_searches');

      await expectLater(
        buildRepository().reverse(0, 0),
        throwsApiError(ApiErrorCode.tooManyPlaceSearches),
      );
    });
  });
}
