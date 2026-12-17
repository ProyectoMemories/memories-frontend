import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'albums_repository.dart';
import 'api_client.dart' show bearerAuthExtra, memoriesApiProvider;
import 'api_error.dart';
import 'api_image.dart';
import 'photo.dart';

export 'photo.dart';

/// Único punto de la app que usa los endpoints de fotos y portada
/// (design.md §12.2). Un álbum o una foto ajena llega como 404 (D60).
class PhotosRepository {
  PhotosRepository({required api.MemoriesApi client})
    : _dio = client.dio,
      _readPhoto = ((data) => client.serializers.deserializeWith(
        api.PhotoResponse.serializer,
        data,
      )!),
      _photos = client.getPhotosApi(),
      _cover = client.getCoverApi();

  final Dio _dio;
  final api.PhotoResponse Function(Object? data) _readPhoto;
  final api.PhotosApi _photos;
  final api.CoverApi _cover;

  // Los endpoints de bytes del cliente generado no devuelven los bytes (la
  // API no declara un esquema binario): ApiImage los pide con el mismo dio.
  static String _photoPath(String albumId, String photoId) =>
      '/api/v1/albums/$albumId/photos/$photoId';

  /// Miniatura para la cuadrícula y la tarjeta de Inicio.
  ImageProvider thumbnail(String albumId, String photoId) =>
      ApiImage('${_photoPath(albumId, photoId)}/thumbnail', dio: _dio);

  /// La foto completa, para la pantalla "Foto".
  ImageProvider file(String albumId, String photoId) =>
      ApiImage('${_photoPath(albumId, photoId)}/file', dio: _dio);

  /// La portada subida. Su ruta no cambia al cambiarla: quien la cambia la
  /// saca del imageCache con `evict` (design.md §12.3).
  ImageProvider cover(String albumId) =>
      ApiImage('/api/v1/albums/$albumId/cover', dio: _dio);

  /// Una página de fotos del álbum, en el orden que decide la API (HU-18).
  Future<PhotoPage> photos(String albumId, {String? cursor}) async {
    final body = await readApi(
      () => _photos.listPhotosApiV1AlbumsAlbumIdPhotosGet(
        albumId: albumId,
        cursor: cursor,
      ),
    );
    return PhotoPage(
      items: [for (final item in body.items) _toPhoto(item)],
      nextCursor: body.nextCursor,
    );
  }

  /// Sube una foto con su fecha (HU-17) y, si se eligió, su lugar (HU-21).
  /// El día va solo si se eligió (RN-81).
  Future<Photo> upload(
    String albumId,
    PickedPhoto photo,
    PhotoDate date, {
    PhotoLocation? location,
  }) async {
    final body = await readApi(
      () => _photos.uploadPhotoApiV1AlbumsAlbumIdPhotosPost(
        albumId: albumId,
        file: _toFile(photo),
        year: date.year,
        month: date.month,
        day: date.day,
        locationName: location?.name,
        latitude: location?.latitude,
        longitude: location?.longitude,
      ),
    );
    return _toPhoto(body);
  }

  /// Cambia la fecha, el lugar o los dos (HU-24, RN-83).
  ///
  /// Se arma a mano con el `dio` del cliente: el método generado no manda
  /// los campos en null, y "sin día" (`"day": null`) y "quitar el lugar"
  /// (`"location": null`) los necesitan (design.md §14.7).
  Future<Photo> update(
    String albumId,
    String photoId,
    PhotoChanges changes,
  ) async {
    final body = await readApi(
      () => _dio.patch<Object>(
        _photoPath(albumId, photoId),
        data: _changesJson(changes),
        options: Options(extra: bearerAuthExtra),
      ),
    );
    return _toPhoto(_readPhoto(body));
  }

  static Map<String, Object?> _changesJson(PhotoChanges changes) => {
    if (changes.date case final date?) ...{
      'year': date.year,
      'month': date.month,
      'day': date.day,
    },
    if (changes.locationChanged)
      'location': switch (changes.location) {
        null => null,
        final location => {
          'name': location.name,
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
      },
  };

  /// Borra una foto (HU-19). Si ya no estaba, el resultado es el mismo.
  Future<void> delete(String albumId, String photoId) async {
    try {
      await _photos.deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete(
        albumId: albumId,
        photoId: photoId,
      );
    } on DioException catch (error) {
      final apiError = ApiError.fromDio(error);
      if (apiError.code != ApiErrorCode.notFound) throw apiError;
    }
  }

  /// Pone una foto del álbum como portada (HU-20, D98).
  Future<Album> setCover(String albumId, String photoId) async =>
      AlbumsRepository.toAlbum(
        await readApi(
          () => _cover.setCoverPhotoApiV1AlbumsAlbumIdCoverPut(
            albumId: albumId,
            setCoverRequest: api.SetCoverRequest((b) => b..photoId = photoId),
          ),
        ),
      );

  /// Sube una imagen solo para la portada; no se suma a las fotos (D98).
  Future<Album> uploadCover(String albumId, PickedPhoto photo) async =>
      AlbumsRepository.toAlbum(
        await readApi(
          () => _cover.uploadCoverApiV1AlbumsAlbumIdCoverUploadPut(
            albumId: albumId,
            file: _toFile(photo),
          ),
        ),
      );

  /// Quita la portada; el álbum vuelve al color de su categoría.
  Future<void> removeCover(String albumId) async {
    try {
      await _cover.removeCoverApiV1AlbumsAlbumIdCoverDelete(albumId: albumId);
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  // Desde bytes, no desde una ruta: así sirve también en web.
  static MultipartFile _toFile(PickedPhoto photo) =>
      MultipartFile.fromBytes(photo.bytes, filename: photo.name);

  static Photo _toPhoto(api.PhotoResponse body) {
    final uploader = body.uploadedBy;
    return Photo(
      id: body.id,
      takenOn: PhotoDate(
        body.takenOn.year,
        body.takenOn.month,
        body.dayKnown ? body.takenOn.day : null,
      ),
      width: body.widthPx,
      height: body.heightPx,
      uploadedBy: uploader == null
          ? null
          : AlbumOwner(
              firstName: uploader.firstName,
              paternalSurname: uploader.paternalSurname,
              username: uploader.username,
            ),
      createdAt: body.createdAt,
      location: switch (body.location) {
        null => null,
        final place => PhotoLocation(
          place.name,
          place.latitude.toDouble(),
          place.longitude.toDouble(),
        ),
      },
    );
  }
}

final photosRepositoryProvider = Provider<PhotosRepository>(
  (ref) => PhotosRepository(client: ref.watch(memoriesApiProvider)),
);
