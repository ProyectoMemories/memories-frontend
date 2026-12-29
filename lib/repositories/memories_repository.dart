import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'album.dart' show AlbumOwner;
import 'api_bytes.dart';
import 'api_client.dart' show memoriesApiProvider;
import 'api_error.dart';
import 'api_image.dart';
import 'memory.dart';

export 'api_bytes.dart' show ApiFile;
export 'memory.dart';

/// Único punto de la app que usa los endpoints de recuerdos (M1, design.md
/// §2 y §5). Un álbum o un recuerdo ajeno llega como 404 (D60).
class MemoriesRepository {
  MemoriesRepository({required api.MemoriesApi client})
    : _dio = client.dio,
      _api = client.getMemoryApi();

  final Dio _dio;
  final api.MemoryApi _api;

  static String _memoryPath(String albumId, String memoryId) =>
      '/api/v1/albums/$albumId/memories/$memoryId';

  static String _pagePath(String albumId, String memoryId, int position) =>
      '${_memoryPath(albumId, memoryId)}/pages/$position';

  /// Una página del recuerdo (1440 × 1800), para el visor. [position] desde 1.
  ImageProvider page(String albumId, String memoryId, int position) =>
      ApiImage('${_pagePath(albumId, memoryId, position)}/file', dio: _dio);

  /// La miniatura de una página (480 × 600), para la tarjeta.
  ImageProvider thumbnail(String albumId, String memoryId, int position) =>
      ApiImage(
        '${_pagePath(albumId, memoryId, position)}/thumbnail',
        dio: _dio,
      );

  /// Los bytes de una página, para descargarla (RF-22, D105).
  Future<ApiFile> downloadPage(String albumId, String memoryId, int position) =>
      getApiBytes(_dio, '${_pagePath(albumId, memoryId, position)}/file');

  /// Una página de recuerdos, del más nuevo al más antiguo (HU-01).
  Future<MemoryPage> list(String albumId, {String? cursor}) async {
    final body = await readApi(
      () => _api.listMemoriesApiV1AlbumsAlbumIdMemoriesGet(
        albumId: albumId,
        cursor: cursor,
      ),
    );
    return MemoryPage(
      items: [for (final item in body.items) _toMemory(item)],
      nextCursor: body.nextCursor,
    );
  }

  /// Un recuerdo, para saber si ya está listo (HU-04).
  Future<Memory> get(String albumId, String memoryId) async => _toMemory(
    await readApi(
      () => _api.getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet(
        albumId: albumId,
        memoryId: memoryId,
      ),
    ),
  );

  /// Genera un recuerdo con [items] en ese orden (HU-03). Vuelve "generándose".
  Future<Memory> generate(
    String albumId,
    String title,
    List<MemoryItem> items,
  ) async => _toMemory(
    await readApi(
      () => _api.generateMemoryApiV1AlbumsAlbumIdMemoriesPost(
        albumId: albumId,
        generateMemoryRequest: api.GenerateMemoryRequest(
          (b) => b
            ..title = title
            ..items.addAll([for (final item in items) _toRequest(item)]),
        ),
      ),
    ),
  );

  /// Borra el recuerdo completo (HU-07, RN-58).
  Future<void> delete(String albumId, String memoryId) async {
    try {
      await _api.deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete(
        albumId: albumId,
        memoryId: memoryId,
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  static api.MemoryItemRequest _toRequest(MemoryItem item) => switch (item) {
    PhotoItem(:final photoId, :final withText) => api.MemoryItemRequest(
      (b) => b
        ..photoId = photoId
        ..withDescription = withText,
    ),
    TextItem(:final descriptionId) => api.MemoryItemRequest(
      (b) => b..descriptionId = descriptionId,
    ),
  };

  static Memory _toMemory(api.MemoryResponse body) {
    final creator = body.createdBy;
    return Memory(
      id: body.id,
      title: body.title,
      type: body.outputType == api.MemoryOutput.book
          ? MemoryType.book
          : MemoryType.collage,
      status: switch (body.status) {
        api.MemoryStatus.ready => MemoryStatus.ready,
        api.MemoryStatus.failed => MemoryStatus.failed,
        _ => MemoryStatus.generating,
      },
      generatedAt: body.generatedAt,
      createdBy: creator == null
          ? null
          : AlbumOwner(
              firstName: creator.firstName,
              paternalSurname: creator.paternalSurname,
              username: creator.username,
            ),
      pageCount: body.pageCount,
      photoCount: body.photoCount,
      textCount: body.textCount,
      canDelete: body.canDelete,
    );
  }
}

final memoriesRepositoryProvider = Provider<MemoriesRepository>(
  (ref) => MemoriesRepository(client: ref.watch(memoriesApiProvider)),
);
