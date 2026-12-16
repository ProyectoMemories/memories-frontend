import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/api_image.dart';

import 'fake_http_adapter.dart';

/// PNG de 1 × 1 píxel.
final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

ResponseBody pngReply() => ResponseBody.fromBytes(
  pngBytes,
  200,
  headers: {
    Headers.contentTypeHeader: ['image/png'],
  },
);

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => pngReply());
    dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  });

  /// Resuelve la imagen y devuelve su ancho, o lanza el error de carga.
  Future<int> load(ImageProvider image) {
    final done = Completer<int>();
    image
        .resolve(ImageConfiguration.empty)
        .addListener(
          ImageStreamListener(
            (info, _) => done.complete(info.image.width),
            onError: (error, _) => done.completeError(error),
          ),
        );
    return done.future;
  }

  test('dos imágenes con la misma ruta son la misma clave de caché', () {
    final other = Dio();

    expect(ApiImage('/a', dio: dio), ApiImage('/a', dio: other));
    expect(
      ApiImage('/a', dio: dio).hashCode,
      ApiImage('/a', dio: other).hashCode,
    );
    expect(ApiImage('/a', dio: dio), isNot(ApiImage('/b', dio: dio)));
  });

  testWidgets('pide los bytes con el token y decodifica la imagen', (
    tester,
  ) async {
    final width = await tester.runAsync(
      () => load(ApiImage('/api/v1/foto', dio: dio)),
    );

    expect(width, 1);
    final request = adapter.requests.single;
    expect(request.path, '/api/v1/foto');
    expect(request.responseType, ResponseType.bytes);
    // Sin esta marca SessionInterceptor no pondría el token.
    expect(request.extra['secure'], isNotEmpty);
  });

  testWidgets('una imagen ya vista no se vuelve a pedir', (tester) async {
    await tester.runAsync(() => load(ApiImage('/api/v1/foto', dio: dio)));
    await tester.runAsync(() => load(ApiImage('/api/v1/foto', dio: dio)));

    expect(adapter.requests, hasLength(1));
  });

  testWidgets('un error de la API llega como error de la imagen', (
    tester,
  ) async {
    adapter.handler = (_) async => apiError(404, 'not_found');

    final error = await tester.runAsync(
      () =>
          load(ApiImage('/api/v1/foto', dio: dio))
              .then<Object?>((_) => null, onError: (Object error) => error),
    );

    expect(
      error,
      isA<ApiError>().having((e) => e.code, 'code', ApiErrorCode.notFound),
    );
  });
}
