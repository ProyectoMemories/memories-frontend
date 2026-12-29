import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'album.dart';
import 'api_client.dart' show memoriesApiProvider;
import 'api_error.dart';
import 'description.dart';

export 'description.dart';

/// Único punto de la app que usa los endpoints de textos (A5, design.md
/// §18.2). Un álbum, texto o foto ajenos llegan como 404 (D60).
class DescriptionsRepository {
  DescriptionsRepository({required api.MemoriesApi client})
    : _api = client.getDescriptionsApi();

  final api.DescriptionsApi _api;

  /// Una página de textos sueltos, en el orden del álbum (HU-41, RN-94).
  Future<DescriptionPage> list(String albumId, {String? cursor}) async {
    final body = await readApi(
      () => _api.listDescriptionsApiV1AlbumsAlbumIdDescriptionsGet(
        albumId: albumId,
        cursor: cursor,
      ),
    );
    return DescriptionPage(
      items: [for (final item in body.items) toDescription(item)],
      nextCursor: body.nextCursor,
    );
  }

  /// Escribe un texto suelto (HU-40).
  Future<Description> write(String albumId, String text) async => toDescription(
    await readApi(
      () => _api.writeDescriptionApiV1AlbumsAlbumIdDescriptionsPost(
        albumId: albumId,
        descriptionRequest: _request(text),
      ),
    ),
  );

  /// Corrige un texto suelto (HU-43, RN-90).
  Future<Description> change(
    String albumId,
    String id,
    String text,
  ) async => toDescription(
    await readApi(
      () => _api
          .changeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch(
            albumId: albumId,
            descriptionId: id,
            descriptionRequest: _request(text),
          ),
    ),
  );

  /// Escribe, corrige o reemplaza el texto de una foto (HU-42, RN-91): el
  /// de una foto va siempre por aquí (backend design §15.1).
  Future<Description> setOnPhoto(
    String albumId,
    String photoId,
    String text,
  ) async => toDescription(
    await readApi(
      () =>
          _api.setPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut(
            albumId: albumId,
            photoId: photoId,
            descriptionRequest: _request(text),
          ),
    ),
  );

  /// Borra un texto suelto o el de una foto (HU-44).
  Future<void> delete(String albumId, String id) async {
    try {
      await _api
          .deleteDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdDelete(
            albumId: albumId,
            descriptionId: id,
          );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  /// Guarda el orden de todos los textos sueltos del álbum (HU-48, RN-94).
  Future<void> arrange(String albumId, List<String> descriptionIds) async {
    try {
      await _api.arrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut(
        albumId: albumId,
        arrangeTextsRequest: api.ArrangeTextsRequest(
          (b) => b..descriptionIds.replace(descriptionIds),
        ),
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  static api.DescriptionRequest _request(String text) =>
      api.DescriptionRequest((b) => b..text = text);

  /// También lo usa el repositorio de fotos: cada foto trae su texto (P5).
  static Description toDescription(api.DescriptionResponse body) {
    final author = body.writtenBy;
    return Description(
      id: body.id,
      photoId: body.photoId,
      text: body.text,
      writtenBy: author == null
          ? null
          : AlbumOwner(
              firstName: author.firstName,
              paternalSurname: author.paternalSurname,
              username: author.username,
            ),
      createdAt: body.createdAt,
      updatedAt: body.updatedAt,
      canChange: body.canChange,
      canDelete: body.canDelete,
    );
  }
}

final descriptionsRepositoryProvider = Provider<DescriptionsRepository>(
  (ref) => DescriptionsRepository(client: ref.watch(memoriesApiProvider)),
);
