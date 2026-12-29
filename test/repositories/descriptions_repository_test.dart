import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'albums_repository_test.dart' show albumId;
import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const textId = '0193a7e2-0000-7000-8000-0000000000d1';
const photoId = '0193a7e2-0000-7000-8000-0000000000f1';

Map<String, Object?> textBody({
  String id = textId,
  String? photoId,
  String text = 'Fue la primera vez que viajamos todos juntos.',
  Map<String, Object?>? writtenBy = const {
    'first_name': 'Ana',
    'paternal_surname': 'Ríos',
    'username': 'ana.rios',
  },
  bool canChange = true,
  bool canDelete = true,
}) => {
  'id': id,
  'photo_id': photoId,
  'text': text,
  'written_by': writtenBy,
  'created_at': '2026-12-27T15:04:05Z',
  'updated_at': '2026-12-27T16:04:05Z',
  'can_change': canChange,
  'can_delete': canDelete,
};

void main() {
  late FakeHttpAdapter adapter;

  DescriptionsRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return DescriptionsRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter((_) async => jsonReply(200, textBody())),
  );

  test('list pide la página con el cursor y traduce cada texto', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'items': [
        textBody(),
        textBody(id: 'otro', writtenBy: null, canChange: false),
      ],
      'next_cursor': 'c-1',
    });

    final page = await buildRepository().list(albumId, cursor: 'c-0');

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/albums/$albumId/descriptions');
    expect(request.queryParameters, {'cursor': 'c-0'});
    expect(page.nextCursor, 'c-1');
    final [first, second] = page.items;
    expect(first.id, textId);
    expect(first.photoId, isNull);
    expect(first.text, startsWith('Fue la primera'));
    expect(first.writtenBy?.fullName, 'Ana Ríos');
    expect(first.createdAt, DateTime.utc(2026, 12, 27, 15, 4, 5));
    expect(first.updatedAt, DateTime.utc(2026, 12, 27, 16, 4, 5));
    expect((first.canChange, first.canDelete), (true, true));
    // Cuenta eliminada (RN-15).
    expect(second.writtenBy, isNull);
    expect(second.canChange, isFalse);
  });

  test('write manda el texto por POST', () async {
    adapter.handler = (_) async => jsonReply(201, textBody());

    final text = await buildRepository().write(albumId, 'Hola');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/albums/$albumId/descriptions');
    expect(request.data, {'text': 'Hola'});
    expect(text.id, textId);
  });

  test('change manda el texto por PATCH al texto', () async {
    await buildRepository().change(albumId, textId, 'Corregido');

    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.path, '/api/v1/albums/$albumId/descriptions/$textId');
    expect(request.data, {'text': 'Corregido'});
  });

  test('setOnPhoto manda el texto por PUT a la foto', () async {
    adapter.handler = (_) async => jsonReply(200, textBody(photoId: photoId));

    final text = await buildRepository().setOnPhoto(albumId, photoId, 'Ahí');

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/api/v1/albums/$albumId/photos/$photoId/description');
    expect(request.data, {'text': 'Ahí'});
    expect(text.photoId, photoId);
  });

  test('delete llama a su ruta', () async {
    adapter.handler = (_) async => ResponseBody.fromString('', 204);

    await buildRepository().delete(albumId, textId);

    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/api/v1/albums/$albumId/descriptions/$textId');
  });

  test('pasa los errores de la API', () async {
    adapter.handler = (_) async => apiError(403, 'album_permission_denied');
    await expectLater(
      buildRepository().write(albumId, 'Hola'),
      throwsApiError(ApiErrorCode.albumPermissionDenied),
    );

    adapter.handler = (_) async => apiError(404, 'not_found');
    await expectLater(
      buildRepository().delete(albumId, textId),
      throwsApiError(ApiErrorCode.notFound),
    );
  });

  test('invalid_description llega con su código', () async {
    adapter.handler = (_) async => apiError(422, 'invalid_description');
    await expectLater(
      buildRepository().write(albumId, 'x'),
      throwsApiError(ApiErrorCode.invalidDescription),
    );
  });

  group('arrange', () {
    test('manda PUT con todos los textos sueltos en el orden nuevo', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository().arrange(albumId, ['t2', 't1', 't3']);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/albums/$albumId/descriptions/order');
      expect(request.data, {
        'description_ids': ['t2', 't1', 't3'],
      });
    });

    for (final (status, wire, code) in [
      (409, 'text_order_outdated', ApiErrorCode.textOrderOutdated),
      (409, 'text_order_changed', ApiErrorCode.textOrderChanged),
      (422, 'invalid_text_order', ApiErrorCode.invalidTextOrder),
      (403, 'album_permission_denied', ApiErrorCode.albumPermissionDenied),
    ]) {
      test('$status $wire llega como $code', () async {
        adapter.handler = (_) async => apiError(status, wire);

        await expectLater(
          buildRepository().arrange(albumId, ['t1']),
          throwsApiError(code),
        );
      });
    }
  });
}
