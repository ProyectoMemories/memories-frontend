import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'albums_repository.dart';
import 'api_bytes.dart';
import 'api_client.dart' show memoriesApiProvider;
import 'api_error.dart';
import 'api_image.dart';
import 'descriptions_repository.dart' show DescriptionsRepository;
import 'patch_with_nulls.dart';
import 'photo.dart';

export 'api_bytes.dart' show ApiFile;
export 'photo.dart';

/// Único punto de la app que usa los endpoints de fotos y portada
/// (design.md §12.2). Un álbum o una foto ajena llega como 404 (D60).
class PhotosRepository {
  PhotosRepository({required api.MemoriesApi client})
    : _client = client,
      _dio = client.dio,
      _photos = client.getPhotosApi(),
      _cover = client.getCoverApi();

  final api.MemoriesApi _client;
  final Dio _dio;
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

  /// Los bytes de la foto guardada, para descargarla (A4c, D105). Es el
  /// mismo archivo que se ve en "Foto": sin EXIF (RN-86).
  Future<ApiFile> download(String albumId, String photoId) =>
      getApiBytes(_dio, '${_photoPath(albumId, photoId)}/file');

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

  /// Guarda el orden del álbum (HU-30, RN-89): todas sus fotos, en el orden
  /// nuevo.
  Future<void> arrange(String albumId, List<String> photoIds) async {
    try {
      await _photos.arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut(
        albumId: albumId,
        arrangePhotosRequest: api.ArrangePhotosRequest(
          (b) => b..photoIds.replace(photoIds),
        ),
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  /// Sube una foto con su fecha (HU-17) y, si se eligió, su lugar (HU-21).
  /// El mes y el día van solo si se eligieron (RN-85).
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

  /// Cambia la fecha, el lugar o los dos (HU-24, RN-83). "Sin mes", "Sin
  /// día" y "quitar el lugar" mandan `null` a propósito: va por [patchWithNulls],
  /// porque el cliente generado los omite (design.md §14.8).
  Future<Photo> update(
    String albumId,
    String photoId,
    PhotoChanges changes,
  ) async {
    final date = changes.date;
    // El lugar va solo si cambió, aunque [changes] traiga el de antes.
    final location = changes.locationChanged ? changes.location : null;
    final request = api.UpdatePhotoRequest(
      (b) => b
        ..year = date?.year
        ..month = date?.month
        ..day = date?.day
        ..location = location == null
            ? null
            : (api.LocationRequestBuilder()
                ..name = location.name
                ..latitude = location.latitude
                ..longitude = location.longitude),
    );
    final photo = await patchWithNulls(
      _client,
      path: _photoPath(albumId, photoId),
      request: _client.serializers.serializeWith(
        api.UpdatePhotoRequest.serializer,
        request,
      ),
      nulls: [
        if (date != null && date.month == null) 'month',
        if (date != null && date.day == null) 'day',
        if (changes.locationChanged && location == null) 'location',
      ],
      decode: (data) => _client.serializers.deserializeWith(
        api.PhotoResponse.serializer,
        data,
      ),
    );
    return _toPhoto(photo);
  }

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

  // La API guarda el 1 de enero o el día 1 cuando no se sabe (RN-62):
  // date_precision dice qué partes son de verdad.
  static PhotoDate _toDate(
    api.Date date,
    api.PhotoResponseDatePrecisionEnum precision,
  ) => switch (precision) {
    api.PhotoResponseDatePrecisionEnum.year => PhotoDate(date.year),
    api.PhotoResponseDatePrecisionEnum.month => PhotoDate(
      date.year,
      date.month,
    ),
    _ => PhotoDate(date.year, date.month, date.day),
  };

  static Photo _toPhoto(api.PhotoResponse body) {
    final uploader = body.uploadedBy;
    return Photo(
      id: body.id,
      takenOn: _toDate(body.takenOn, body.datePrecision),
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
      description: switch (body.description) {
        null => null,
        final text => DescriptionsRepository.toDescription(text),
      },
    );
  }
}

final photosRepositoryProvider = Provider<PhotosRepository>(
  (ref) => PhotosRepository(client: ref.watch(memoriesApiProvider)),
);
