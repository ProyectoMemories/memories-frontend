import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const albumId = '0193a7e2-0000-7000-8000-0000000000a1';

Map<String, Object?> albumBody({
  String id = albumId,
  String name = 'Viaje de promoción',
  String? baseCategory = 'travel',
  String? customCategory,
  String? description,
  String? dateStart,
  String? dateEnd,
  String role = 'owner',
  List<Map<String, Object?>>? tags,
  String photoOrder = 'taken_desc',
}) => {
  'id': id,
  'name': name,
  'base_category': baseCategory,
  'custom_category': customCategory,
  'description': description,
  'date_start': dateStart,
  'date_end': dateEnd,
  'role': role,
  'created_at': '2026-12-10T15:04:05Z',
  'updated_at': '2026-12-10T15:04:05Z',
  'tags': ?tags,
  'photo_order': photoOrder,
};

/// Un álbum de la lista: trae a su dueño (A3b, design.md §11.1).
Map<String, Object?> listedBody({String role = 'owner', String? name}) => {
  ...albumBody(role: role, name: name ?? 'Viaje de promoción'),
  'owner': {
    'first_name': 'Ana',
    'paternal_surname': 'Ríos',
    'username': 'ana.rios',
  },
};

void main() {
  late FakeHttpAdapter adapter;

  AlbumsRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return AlbumsRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter((_) async => jsonReply(200, albumBody())),
  );

  group('myAlbums', () {
    test('pide la página y traduce cada álbum', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [
          {
            ...listedBody(),
            'date_start': '2026-03-12',
            'date_end': '2026-03-16',
          },
          {
            ...listedBody(role: 'viewer', name: 'Los del cole'),
            'base_category': null,
            'custom_category': 'Colegio',
          },
        ],
        'next_cursor': 'cursor-1',
      });

      final page = await buildRepository().myAlbums(cursor: 'cursor-0');

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/v1/albums');
      expect(request.queryParameters, {'limit': 20, 'cursor': 'cursor-0'});
      expect(page.nextCursor, 'cursor-1');
      final [travel, school] = page.items;
      expect(
        travel.category,
        const AlbumCategory.base(AlbumBaseCategory.travel),
      );
      expect(travel.category.label, 'Viajes');
      expect(
        travel.dates,
        AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
      );
      expect(travel.isOwner, isTrue);
      expect(school.category, const AlbumCategory.custom('Colegio'));
      expect(school.dates, isNull);
      expect(school.role, AlbumRole.viewer);
      expect(school.owner?.fullName, 'Ana Ríos');
      expect(school.owner?.username, 'ana.rios');
    });

    test('un rol que la app no conoce es ApiError', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [listedBody(role: 'admin')],
        'next_cursor': null,
      });

      await expectLater(
        buildRepository().myAlbums(),
        throwsApiError(ApiErrorCode.unknown),
      );
    });
  });

  test('album pide el álbum por id; 404 llega como notFound', () async {
    final album = await buildRepository().album(albumId);
    expect(adapter.requests.single.path, '/api/v1/albums/$albumId');
    expect(album.name, 'Viaje de promoción');

    adapter.handler = (_) async => apiError(404, 'not_found');
    await expectLater(
      buildRepository().album(albumId),
      throwsApiError(ApiErrorCode.notFound),
    );
  });

  test(
    'album trae el orden de las fotos; la lista usa el de por defecto',
    () async {
      adapter.handler = (_) async =>
          jsonReply(200, albumBody(photoOrder: 'custom'));
      expect(
        (await buildRepository().album(albumId)).photoOrder,
        PhotoOrder.custom,
      );

      adapter.handler = (_) async => jsonReply(200, {
        'items': [listedBody()],
        'next_cursor': null,
      });
      final page = await buildRepository().myAlbums();
      expect(page.items.single.photoOrder, PhotoOrder.takenDesc);
    },
  );

  test('poner etiquetas no pierde el orden de las fotos', () {
    const album = Album(
      id: albumId,
      name: 'Viaje',
      category: AlbumCategory.base(AlbumBaseCategory.travel),
      description: null,
      dates: null,
      role: AlbumRole.owner,
      photoOrder: PhotoOrder.custom,
    );

    expect(album.withTags(const []).photoOrder, PhotoOrder.custom);
  });

  test('album trae las etiquetas con removable; la lista no trae', () async {
    adapter.handler = (_) async => jsonReply(
      200,
      albumBody(
        tags: [
          {'name': 'cusco', 'removable': true},
          {'name': 'promo2026', 'removable': false},
        ],
      ),
    );

    final album = await buildRepository().album(albumId);

    expect(album.tags, const [
      AlbumTag('cusco', removable: true),
      AlbumTag('promo2026', removable: false),
    ]);
    expect(album.canTag, isTrue);

    adapter.handler = (_) async => jsonReply(200, {
      'items': [listedBody(role: 'viewer')],
      'next_cursor': null,
    });
    final [listed] = (await buildRepository().myAlbums()).items;
    expect(listed.tags, isEmpty);
    expect(listed.canTag, isFalse);
  });

  group('etiquetas', () {
    test('addTag manda el nombre y devuelve todas las del álbum', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'tags': [
          {'name': 'cusco', 'removable': true},
          {'name': 'lima', 'removable': false},
        ],
      });

      final tags = await buildRepository().addTag(albumId, '#Cusco');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/albums/$albumId/tags');
      expect(request.data, {'name': '#Cusco'});
      expect(tags, const [
        AlbumTag('cusco', removable: true),
        AlbumTag('lima', removable: false),
      ]);
    });

    test('addTag: 422 invalid_tag llega como invalidTag', () async {
      adapter.handler = (_) async => apiError(422, 'invalid_tag');
      await expectLater(
        buildRepository().addTag(albumId, 'a b'),
        throwsApiError(ApiErrorCode.invalidTag),
      );
    });

    test('addTag: 422 too_many_tags llega como tooManyTags', () async {
      adapter.handler = (_) async => apiError(422, 'too_many_tags');
      await expectLater(
        buildRepository().addTag(albumId, 'otra'),
        throwsApiError(ApiErrorCode.tooManyTags),
      );
    });

    test('removeTag codifica el nombre en la ruta', () async {
      adapter.handler = (_) async => ResponseBody.fromString('', 204);

      await buildRepository().removeTag(albumId, 'año');

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.uri.path, '/api/v1/albums/$albumId/tags/a%C3%B1o');
    });

    test('removeTag: 403 llega como albumPermissionDenied', () async {
      adapter.handler = (_) async => apiError(403, 'album_permission_denied');
      await expectLater(
        buildRepository().removeTag(albumId, 'cusco'),
        throwsApiError(ApiErrorCode.albumPermissionDenied),
      );
    });
  });

  group('create', () {
    test('manda la categoría base y un solo día', () async {
      await buildRepository().create(
        AlbumDraft(
          name: 'Viaje de promoción',
          category: const AlbumCategory.base(AlbumBaseCategory.travel),
          dates: AlbumDates(DateTime(2026, 3, 12)),
        ),
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/albums');
      expect(request.data, {
        'name': 'Viaje de promoción',
        'base_category': 'travel',
        'date_start': '2026-03-12',
      });
    });

    test('manda la personalizada, el rango y la descripción', () async {
      await buildRepository().create(
        AlbumDraft(
          name: 'Cole',
          category: const AlbumCategory.custom('Colegio'),
          description: 'Los de siempre',
          dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
        ),
      );

      expect(adapter.requests.single.data, {
        'name': 'Cole',
        'custom_category': 'Colegio',
        'description': 'Los de siempre',
        'date_start': '2026-03-12',
        'date_end': '2026-03-16',
      });
    });

    test('409 album_name_taken llega con su código', () async {
      adapter.handler = (_) async => apiError(409, 'album_name_taken');

      await expectLater(
        buildRepository().create(
          const AlbumDraft(
            name: 'Familia',
            category: AlbumCategory.base(AlbumBaseCategory.family),
          ),
        ),
        throwsApiError(ApiErrorCode.albumNameTaken),
      );
    });
  });

  group('update', () {
    Future<Object?> sent(AlbumChanges changes) async {
      await buildRepository().update(albumId, changes);
      final request = adapter.requests.last;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/v1/albums/$albumId');
      return request.data;
    }

    test('solo lo que cambió', () async {
      expect(await sent(const AlbumChanges(name: 'Promo')), {'name': 'Promo'});
    });

    test('va marcado como endpoint con token', () async {
      await sent(const AlbumChanges(name: 'Promo'));
      expect(adapter.requests.single.extra['secure'], isNotEmpty);
    });

    test('una categoría base borra la personalizada, y al revés', () async {
      expect(
        await sent(
          const AlbumChanges(
            category: AlbumCategory.base(AlbumBaseCategory.family),
          ),
        ),
        {'base_category': 'family', 'custom_category': null},
      );
      expect(
        await sent(const AlbumChanges(category: AlbumCategory.custom('Cole'))),
        {'custom_category': 'Cole', 'base_category': null},
      );
    });

    test('quitar la descripción y la fecha manda null', () async {
      expect(
        await sent(
          const AlbumChanges(description: (value: null), dates: (value: null)),
        ),
        {'description': null, 'date_start': null, 'date_end': null},
      );
    });

    test('un solo día borra el fin guardado', () async {
      expect(
        await sent(
          AlbumChanges(dates: (value: AlbumDates(DateTime(2026, 3, 12)))),
        ),
        {'date_start': '2026-03-12', 'date_end': null},
      );
    });

    test('el orden de las fotos va con su nombre de la API', () async {
      expect(
        await sent(const AlbumChanges(photoOrder: PhotoOrder.uploadedDesc)),
        {'photo_order': 'uploaded_desc'},
      );
    });

    test('403 album_permission_denied llega con su código', () async {
      adapter.handler = (_) async => apiError(403, 'album_permission_denied');

      await expectLater(
        buildRepository().update(albumId, const AlbumChanges(name: 'X')),
        throwsApiError(ApiErrorCode.albumPermissionDenied),
      );
    });
  });

  group('delete', () {
    test('manda DELETE', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository().delete(albumId);

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/albums/$albumId');
    });

    test('404 cuenta como borrado', () async {
      adapter.handler = (_) async => apiError(404, 'not_found');

      await buildRepository().delete(albumId);
    });

    test('otro error sí falla', () async {
      adapter.handler = (_) async => jsonReply(503);

      await expectLater(
        buildRepository().delete(albumId),
        throwsApiError(ApiErrorCode.network),
      );
    });
  });

  group('portada (D98)', () {
    test('el álbum trae la foto de portada', () async {
      adapter.handler = (_) async => jsonReply(200, {
        ...albumBody(tags: []),
        'cover': 'photo',
        'cover_photo_id': 'foto-1',
      });

      final album = await buildRepository().album(albumId);

      expect(album.cover, const AlbumCover.photo('foto-1'));
    });

    test('la lista trae la portada subida o ninguna', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [
          {...listedBody(), 'cover': 'upload', 'cover_photo_id': null},
          {...listedBody(), 'cover': null, 'cover_photo_id': null},
        ],
        'next_cursor': null,
      });

      final page = await buildRepository().myAlbums();

      expect(page.items.map((album) => album.cover), [
        const AlbumCover.upload(),
        null,
      ]);
    });

    test('poner etiquetas no pierde la portada', () {
      const album = Album(
        id: albumId,
        name: 'Viaje',
        category: AlbumCategory.base(AlbumBaseCategory.travel),
        description: null,
        dates: null,
        role: AlbumRole.owner,
        cover: AlbumCover.upload(),
      );

      expect(album.withTags(const []).cover, const AlbumCover.upload());
    });
  });

  test('AlbumDates: mismo día de inicio y fin es un solo día', () {
    final dates = AlbumDates(DateTime(2026, 3, 12, 18), DateTime(2026, 3, 12));
    expect(dates.start, DateTime(2026, 3, 12));
    expect(dates.end, isNull);
  });
}
