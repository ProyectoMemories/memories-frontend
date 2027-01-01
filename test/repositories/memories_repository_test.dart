import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'albums_repository_test.dart' show albumId;
import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const memoryId = '0193a7e2-0000-7000-8000-0000000000e1';

Map<String, Object?> memoryBody({
  String id = memoryId,
  String title = 'Amanecer en Machu Picchu',
  String outputType = 'book',
  String status = 'ready',
  Map<String, Object?>? createdBy = const {
    'first_name': 'Ana',
    'paternal_surname': 'Ríos',
    'username': 'ana.rios',
  },
  int pageCount = 4,
  bool canDelete = true,
}) => {
  'id': id,
  'title': title,
  'output_type': outputType,
  'status': status,
  'generated_at': '2026-12-28T15:04:05Z',
  'created_by': createdBy,
  'page_count': pageCount,
  'photo_count': 3,
  'text_count': 1,
  'can_delete': canDelete,
};

void main() {
  late FakeHttpAdapter adapter;

  MemoriesRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return MemoriesRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter((_) async => jsonReply(200, memoryBody())),
  );

  test('list pide la página con el cursor y traduce cada recuerdo', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'items': [
        memoryBody(),
        memoryBody(
          id: 'otro',
          outputType: 'collage',
          status: 'generating',
          createdBy: null,
          pageCount: 0,
          canDelete: false,
        ),
      ],
      'next_cursor': 'c-1',
    });

    final page = await buildRepository().list(albumId, cursor: 'c-0');

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/albums/$albumId/memories');
    expect(request.queryParameters, {'cursor': 'c-0'});
    expect(page.nextCursor, 'c-1');
    final [book, collage] = page.items;
    expect(book.title, 'Amanecer en Machu Picchu');
    expect(book.type, MemoryType.book);
    expect(book.status, MemoryStatus.ready);
    expect(book.generatedAt, DateTime.utc(2026, 12, 28, 15, 4, 5));
    expect(book.createdBy?.fullName, 'Ana Ríos');
    expect((book.pageCount, book.photoCount, book.textCount), (4, 3, 1));
    expect(book.canDelete, isTrue);
    expect(collage.type, MemoryType.collage);
    expect(collage.isGenerating, isTrue);
    // Cuenta eliminada (RN-15).
    expect(collage.createdBy, isNull);
  });

  test('get trae un recuerdo que falló', () async {
    adapter.handler = (_) async =>
        jsonReply(200, memoryBody(status: 'failed', pageCount: 0));

    final memory = await buildRepository().get(albumId, memoryId);

    expect(
      adapter.requests.single.path,
      '/api/v1/albums/$albumId/memories/$memoryId',
    );
    expect(memory.status, MemoryStatus.failed);
  });

  test('generate manda el título y los elementos en orden', () async {
    adapter.handler = (_) async =>
        jsonReply(202, memoryBody(status: 'generating', pageCount: 0));

    final memory = await buildRepository().generate(albumId, 'Cusco', const [
      PhotoItem('p-1', withText: true),
      TextItem('t-1'),
      PhotoItem('p-2', withText: false),
    ]);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/albums/$albumId/memories');
    final body = request.data is String
        ? jsonDecode(request.data as String)
        : request.data;
    expect(body, {
      'title': 'Cusco',
      'items': [
        {'photo_id': 'p-1', 'with_description': true},
        // El generado manda el valor por defecto; la API lo acepta.
        {'description_id': 't-1', 'with_description': false},
        {'photo_id': 'p-2', 'with_description': false},
      ],
    });
    expect(memory.isGenerating, isTrue);
  });

  test('generate traduce los dos errores nuevos', () async {
    final repository = buildRepository();
    adapter.handler = (_) async => apiError(422, 'too_many_memories');
    await expectLater(
      repository.generate(albumId, 'x', const [TextItem('t')]),
      throwsApiError(ApiErrorCode.tooManyMemories),
    );
    adapter.handler = (_) async => apiError(422, 'invalid_memory');
    await expectLater(
      repository.generate(albumId, 'x', const [TextItem('t')]),
      throwsApiError(ApiErrorCode.invalidMemory),
    );
  });

  test('delete borra y un 404 llega como notFound', () async {
    adapter.handler = (_) async => jsonReply(204);
    await buildRepository().delete(albumId, memoryId);
    expect(adapter.requests.single.method, 'DELETE');
    expect(
      adapter.requests.single.path,
      '/api/v1/albums/$albumId/memories/$memoryId',
    );

    adapter.handler = (_) async => apiError(404, 'not_found');
    await expectLater(
      buildRepository().delete(albumId, memoryId),
      throwsApiError(ApiErrorCode.notFound),
    );
  });

  test('downloadPage pide el archivo de la página', () async {
    adapter.handler = (_) async => ResponseBody.fromBytes(
      [1, 2, 3],
      200,
      headers: {
        Headers.contentTypeHeader: ['image/jpeg'],
      },
    );

    final file = await buildRepository().downloadPage(albumId, memoryId, 2);

    expect(
      adapter.requests.single.path,
      '/api/v1/albums/$albumId/memories/$memoryId/pages/2/file',
    );
    expect(file.bytes, [1, 2, 3]);
    expect(file.contentType, 'image/jpeg');
  });
}
