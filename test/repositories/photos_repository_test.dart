import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/api_image.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'albums_repository_test.dart' show albumBody, albumId;
import 'auth_repository_test.dart' show throwsApiError;
import 'descriptions_repository_test.dart' show textBody;
import 'fake_http_adapter.dart';

const photoId = '0193a7e2-0000-7000-8000-0000000000f1';

Map<String, Object?> photoBody({
  String id = photoId,
  String takenOn = '2026-03-12',
  String datePrecision = 'day',
  Map<String, Object?>? uploadedBy = const {
    'first_name': 'Ana',
    'paternal_surname': 'Ríos',
    'username': 'ana.rios',
  },
  Map<String, Object?>? location,
  Map<String, Object?>? description,
}) => {
  'id': id,
  'taken_on': takenOn,
  'date_precision': datePrecision,
  'width_px': 4000,
  'height_px': 3000,
  'uploaded_by': uploadedBy,
  'created_at': '2026-12-15T15:04:05Z',
  'location': location,
  'description': description,
};

const cusco = PhotoLocation('Machu Picchu, Cusco', -13.163141, -72.544963);
const cuscoJson = {
  'name': 'Machu Picchu, Cusco',
  'latitude': -13.163141,
  'longitude': -72.544963,
};

final picked = PickedPhoto(
  name: 'playa.jpg',
  bytes: Uint8List.fromList([1, 2, 3]),
);

void main() {
  late FakeHttpAdapter adapter;

  PhotosRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return PhotosRepository(client: MemoriesApi(dio: dio));
  }

  Map<String, String> formFields() => {
    for (final field in (adapter.requests.single.data as FormData).fields)
      field.key: field.value,
  };

  setUp(
    () => adapter = FakeHttpAdapter((_) async => jsonReply(200, photoBody())),
  );

  group('photos', () {
    test('pide la página con el cursor y traduce cada foto', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [
          photoBody(),
          photoBody(
            id: 'otra',
            takenOn: '2026-03-01',
            datePrecision: 'month',
            uploadedBy: null,
          ),
          photoBody(id: 'vieja', takenOn: '1998-01-01', datePrecision: 'year'),
        ],
        'next_cursor': 'cursor-1',
      });

      final page = await buildRepository().photos(albumId, cursor: 'c-0');

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/v1/albums/$albumId/photos');
      expect(request.queryParameters, {'cursor': 'c-0'});
      expect(page.nextCursor, 'cursor-1');
      final [first, second, third] = page.items;
      expect(first.id, photoId);
      expect(first.takenOn, const PhotoDate(2026, 3, 12));
      expect((first.width, first.height), (4000, 3000));
      expect(first.uploadedBy?.username, 'ana.rios');
      expect(first.createdAt, DateTime.utc(2026, 12, 15, 15, 4, 5));
      // Lo que no se sabe no se muestra, aunque la API guarde el 1 (RN-85).
      expect(second.takenOn, const PhotoDate(2026, 3));
      expect(second.uploadedBy, isNull);
      expect(third.takenOn, const PhotoDate(1998));
      expect(first.description, isNull);
    });

    test('cada foto trae su texto (A5, P5)', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [photoBody(description: textBody(photoId: photoId))],
        'next_cursor': null,
      });

      final [photo] = (await buildRepository().photos(albumId)).items;

      expect(photo.description?.photoId, photoId);
      expect(photo.description?.writtenBy?.username, 'ana.rios');
    });

    test('pasa invalid_cursor', () async {
      adapter.handler = (_) async => apiError(400, 'invalid_cursor');

      await expectLater(
        buildRepository().photos(albumId, cursor: 'viejo'),
        throwsApiError(ApiErrorCode.invalidCursor),
      );
    });
  });

  group('upload', () {
    test('manda el archivo, el año, el mes y el día', () async {
      final photo = await buildRepository().upload(
        albumId,
        picked,
        const PhotoDate(2026, 3, 12),
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/albums/$albumId/photos');
      expect(formFields(), {'year': '2026', 'month': '3', 'day': '12'});
      final file = (request.data as FormData).files.single;
      expect(file.key, 'file');
      expect(file.value.filename, 'playa.jpg');
      expect(photo.id, photoId);
    });

    test('con lugar manda el nombre y las coordenadas', () async {
      adapter.handler = (_) async =>
          jsonReply(201, photoBody(location: cuscoJson));

      final photo = await buildRepository().upload(
        albumId,
        picked,
        const PhotoDate(2026, 3),
        location: cusco,
      );

      expect(formFields(), {
        'year': '2026',
        'month': '3',
        'location_name': 'Machu Picchu, Cusco',
        'latitude': '-13.163141',
        'longitude': '-72.544963',
      });
      expect(photo.location, cusco);
    });

    test('sin día no manda el campo', () async {
      await buildRepository().upload(albumId, picked, const PhotoDate(2026, 3));

      expect(formFields(), {'year': '2026', 'month': '3'});
    });

    test('solo con el año no manda el mes ni el día', () async {
      await buildRepository().upload(albumId, picked, const PhotoDate(2024));

      expect(formFields(), {'year': '2024'});
    });

    for (final (status, wire, code) in [
      (413, 'photo_too_large', ApiErrorCode.photoTooLarge),
      (422, 'unsupported_photo_type', ApiErrorCode.unsupportedPhotoType),
      (422, 'invalid_photo_date', ApiErrorCode.invalidPhotoDate),
      (422, 'invalid_location', ApiErrorCode.invalidLocation),
      (403, 'album_permission_denied', ApiErrorCode.albumPermissionDenied),
    ]) {
      test('pasa $wire', () async {
        adapter.handler = (_) async => apiError(status, wire);

        await expectLater(
          buildRepository().upload(albumId, picked, const PhotoDate(2026, 3)),
          throwsApiError(code),
        );
      });
    }

    test('el 503 storage_unavailable llega como error de red', () async {
      adapter.handler = (_) async => apiError(503, 'storage_unavailable');

      await expectLater(
        buildRepository().upload(albumId, picked, const PhotoDate(2026, 3)),
        throwsApiError(ApiErrorCode.network),
      );
    });
  });

  group('download', () {
    test('trae los bytes y el tipo de la foto guardada', () async {
      adapter.handler = (_) async => ResponseBody.fromBytes(
        [1, 2, 3],
        200,
        headers: {
          Headers.contentTypeHeader: ['image/png'],
        },
      );

      final file = await buildRepository().download(albumId, photoId);

      expect(file.bytes, [1, 2, 3]);
      expect(file.contentType, 'image/png');
      final request = adapter.requests.single;
      expect(request.path, '/api/v1/albums/$albumId/photos/$photoId/file');
      expect(request.responseType, ResponseType.bytes);
      expect(request.extra['secure'], isNotEmpty);
    });

    test('un 404 llega con su código aunque se pidieron bytes', () async {
      adapter.handler = (_) async => ResponseBody.fromBytes(
        utf8.encode('{"code": "not_found", "message": "x"}'),
        404,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

      await expectLater(
        buildRepository().download(albumId, photoId),
        throwsApiError(ApiErrorCode.notFound),
      );
    });
  });

  group('delete', () {
    test('borra la foto', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository().delete(albumId, photoId);

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/albums/$albumId/photos/$photoId');
    });

    test('un 404 cuenta como borrada', () async {
      adapter.handler = (_) async => apiError(404, 'not_found');

      await buildRepository().delete(albumId, photoId);
    });

    test('un 403 se pasa', () async {
      adapter.handler = (_) async => apiError(403, 'album_permission_denied');

      await expectLater(
        buildRepository().delete(albumId, photoId),
        throwsApiError(ApiErrorCode.albumPermissionDenied),
      );
    });
  });

  group('arrange', () {
    test('manda PUT con todas las fotos en el orden nuevo', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository().arrange(albumId, ['b', 'a', 'c']);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/albums/$albumId/photos/order');
      expect(request.data, {
        'photo_ids': ['b', 'a', 'c'],
      });
    });

    for (final (status, wire, code) in [
      (409, 'photo_order_outdated', ApiErrorCode.photoOrderOutdated),
      (422, 'invalid_photo_order', ApiErrorCode.invalidPhotoOrder),
      (403, 'album_permission_denied', ApiErrorCode.albumPermissionDenied),
      (404, 'not_found', ApiErrorCode.notFound),
    ]) {
      test('pasa $wire', () async {
        adapter.handler = (_) async => apiError(status, wire);

        await expectLater(
          buildRepository().arrange(albumId, ['a']),
          throwsApiError(code),
        );
      });
    }
  });

  test('las imágenes usan la ruta de la miniatura, la foto y la portada', () {
    final repository = buildRepository();

    String path(Object image) => (image as ApiImage).path;
    expect(
      path(repository.thumbnail(albumId, photoId)),
      '/api/v1/albums/$albumId/photos/$photoId/thumbnail',
    );
    expect(
      path(repository.file(albumId, photoId)),
      '/api/v1/albums/$albumId/photos/$photoId/file',
    );
    expect(path(repository.cover(albumId)), '/api/v1/albums/$albumId/cover');
  });

  group('portada', () {
    test('setCover manda la foto y devuelve el álbum', () async {
      adapter.handler = (_) async => jsonReply(200, {
        ...albumBody(tags: []),
        'cover': 'photo',
        'cover_photo_id': photoId,
      });

      final album = await buildRepository().setCover(albumId, photoId);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/albums/$albumId/cover');
      expect(request.data, {'photo_id': photoId});
      expect(album.cover, const AlbumCover.photo(photoId));
    });

    test('uploadCover manda el archivo y devuelve el álbum', () async {
      adapter.handler = (_) async => jsonReply(200, {
        ...albumBody(tags: []),
        'cover': 'upload',
        'cover_photo_id': null,
      });

      final album = await buildRepository().uploadCover(albumId, picked);

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, '/api/v1/albums/$albumId/cover/upload');
      final file = (request.data as FormData).files.single;
      expect((file.key, file.value.filename), ('file', 'playa.jpg'));
      expect(album.cover, const AlbumCover.upload());
    });

    test('removeCover borra la portada', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository().removeCover(albumId);

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/albums/$albumId/cover');
    });

    test('un 403 en la portada se pasa', () async {
      adapter.handler = (_) async => apiError(403, 'album_permission_denied');

      await expectLater(
        buildRepository().removeCover(albumId),
        throwsApiError(ApiErrorCode.albumPermissionDenied),
      );
    });
  });

  group('update', () {
    Future<Photo> update(PhotoChanges changes) =>
        buildRepository().update(albumId, photoId, changes);

    Object? sentJson() => adapter.requests.single.data;

    test('solo la fecha: manda los tres campos, el día en null', () async {
      adapter.handler = (_) async => jsonReply(
        200,
        photoBody(takenOn: '2025-01-01', datePrecision: 'month'),
      );

      final photo = await update(const PhotoChanges(date: PhotoDate(2025, 1)));

      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/v1/albums/$albumId/photos/$photoId');
      expect(sentJson(), {'year': 2025, 'month': 1, 'day': null});
      expect(request.extra['secure'], isNotEmpty);
      expect(photo.takenOn, const PhotoDate(2025, 1));
    });

    test('solo el año: manda el mes y el día en null', () async {
      adapter.handler = (_) async => jsonReply(
        200,
        photoBody(takenOn: '2024-01-01', datePrecision: 'year'),
      );

      final photo = await update(const PhotoChanges(date: PhotoDate(2024)));

      expect(sentJson(), {'year': 2024, 'month': null, 'day': null});
      expect(photo.takenOn, const PhotoDate(2024));
    });

    test('un lugar que no cambió no se manda', () async {
      await update(
        const PhotoChanges(date: PhotoDate(2025, 1, 2), location: cusco),
      );

      expect(sentJson(), {'year': 2025, 'month': 1, 'day': 2});
    });

    test('solo el lugar: no manda la fecha', () async {
      adapter.handler = (_) async =>
          jsonReply(200, photoBody(location: cuscoJson));

      final photo = await update(
        const PhotoChanges(location: cusco, locationChanged: true),
      );

      expect(sentJson(), {'location': cuscoJson});
      expect(photo.location, cusco);
    });

    test('quitar el lugar manda location en null', () async {
      final photo = await update(const PhotoChanges(locationChanged: true));

      expect(sentJson(), {'location': null});
      expect(photo.location, isNull);
    });

    for (final (status, wire, code) in [
      (403, 'album_permission_denied', ApiErrorCode.albumPermissionDenied),
      (404, 'not_found', ApiErrorCode.notFound),
      (422, 'invalid_location', ApiErrorCode.invalidLocation),
      (422, 'invalid_photo_date', ApiErrorCode.invalidPhotoDate),
    ]) {
      test('pasa $wire', () async {
        adapter.handler = (_) async => apiError(status, wire);

        await expectLater(
          update(const PhotoChanges(locationChanged: true)),
          throwsApiError(code),
        );
      });
    }
  });
}
