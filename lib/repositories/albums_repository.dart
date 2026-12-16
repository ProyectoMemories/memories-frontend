import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'album.dart';
import 'api_client.dart';
import 'api_error.dart';
import 'patch_with_nulls.dart';

export 'album.dart';

/// Único punto de la app que usa los endpoints de álbumes (design.md §2).
///
/// Un álbum ajeno llega como 404 (D60): aquí es [ApiErrorCode.notFound].
class AlbumsRepository {
  AlbumsRepository({required api.MemoriesApi client})
    : _client = client,
      _api = client.getAlbumsApi();

  static const _albumsPath = '/api/v1/albums';

  final api.MemoriesApi _client;
  final api.AlbumsApi _api;

  /// Una página de los álbumes que veo, del más nuevo al más antiguo (HU-01).
  Future<AlbumPage> myAlbums({String? cursor}) async {
    final body = await _call(
      () => _api.listMyAlbumsApiV1AlbumsGet(cursor: cursor),
    );
    return AlbumPage(
      items: [for (final item in body.items) _fromSummary(item)],
      nextCursor: body.nextCursor,
    );
  }

  Future<Album> album(String id) async => toAlbum(
    await _call(() => _api.getAlbumApiV1AlbumsAlbumIdGet(albumId: id)),
  );

  Future<Album> create(AlbumDraft draft) async {
    final request = api.CreateAlbumRequest(
      (b) => b
        ..name = draft.name
        ..baseCategory = _toBase(draft.category.base)
        ..customCategory = draft.category.custom
        ..description = draft.description
        ..dateStart = _toDate(draft.dates?.start)
        ..dateEnd = _toDate(draft.dates?.end),
    );
    return toAlbum(
      await _call(
        () => _api.createAlbumApiV1AlbumsPost(createAlbumRequest: request),
      ),
    );
  }

  /// Manda solo lo que [changes] trae, con `null` donde hay que borrar
  /// (design.md §2).
  Future<Album> update(String id, AlbumChanges changes) async {
    final category = changes.category;
    final dates = changes.dates?.value;
    final request = api.UpdateAlbumRequest(
      (b) => b
        ..name = changes.name
        ..baseCategory = _toBase(category?.base)
        ..customCategory = category?.custom
        ..description = changes.description?.value
        ..dateStart = _toDate(dates?.start)
        ..dateEnd = _toDate(dates?.end),
    );
    final album = await patchWithNulls(
      _client,
      path: '$_albumsPath/$id',
      request: _client.serializers.serializeWith(
        api.UpdateAlbumRequest.serializer,
        request,
      ),
      nulls: [
        // La categoría que llega reemplaza a la otra: va en null.
        if (category?.base != null) 'custom_category',
        if (category?.custom != null) 'base_category',
        if (changes.description case (value: null)) 'description',
        if (changes.dates case (value: null)) 'date_start',
        // Un solo día borra el fin guardado, si había un rango.
        if (changes.dates != null && dates?.end == null) 'date_end',
      ],
      decode: (data) => _client.serializers.deserializeWith(
        api.AlbumResponse.serializer,
        data,
      ),
    );
    return toAlbum(album);
  }

  /// Borra el álbum (HU-05). Si ya no existe, el resultado es el mismo.
  Future<void> delete(String id) async {
    try {
      await _api.deleteAlbumApiV1AlbumsAlbumIdDelete(albumId: id);
    } on DioException catch (error) {
      final apiError = ApiError.fromDio(error);
      if (apiError.code != ApiErrorCode.notFound) throw apiError;
    }
  }

  /// Pone una etiqueta (HU-07). La API la normaliza y devuelve todas las del
  /// álbum; si ya estaba, la respuesta es la misma.
  Future<List<AlbumTag>> addTag(String albumId, String name) async {
    final body = await _call(
      () => _api.addAlbumTagApiV1AlbumsAlbumIdTagsPost(
        albumId: albumId,
        addTagRequest: api.AddTagRequest((b) => b..name = name),
      ),
    );
    return _toTags(body.tags);
  }

  /// Quita una etiqueta (HU-08). Si ya no estaba, la API responde igual.
  Future<void> removeTag(String albumId, String name) async {
    try {
      await _api.removeAlbumTagApiV1AlbumsAlbumIdTagsNameDelete(
        albumId: albumId,
        // El cliente generado pone el nombre tal cual en la ruta.
        name: Uri.encodeComponent(name),
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  static Future<T> _call<T>(Future<Response<T>> Function() request) async {
    final Response<T> response;
    try {
      response = await request();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    // Un 200 sin cuerpo no debería llegar; si llega, es un error de la API.
    return response.data ?? (throw const ApiError(ApiErrorCode.unknown));
  }

  /// Traduce un álbum de la API. Lo usa también `PhotosRepository`: las
  /// acciones de la portada devuelven el álbum (design.md §12.2).
  static Album toAlbum(api.AlbumResponse body) => _album(
    id: body.id,
    name: body.name,
    base: body.baseCategory,
    custom: body.customCategory,
    description: body.description,
    start: body.dateStart,
    end: body.dateEnd,
    role: body.role,
    cover: _toCover(body.cover?.name, body.coverPhotoId),
  ).withTags(_toTags(body.tags));

  static List<AlbumTag> _toTags(Iterable<api.TagResponse> tags) => [
    for (final tag in tags) AlbumTag(tag.name, removable: tag.removable),
  ];

  /// La lista no trae etiquetas (design.md §8.1), pero sí el dueño (§11.1).
  static Album _fromSummary(api.AlbumListItemResponse body) => _album(
    id: body.id,
    name: body.name,
    base: body.baseCategory,
    custom: body.customCategory,
    description: body.description,
    start: body.dateStart,
    end: body.dateEnd,
    role: body.role,
    cover: _toCover(body.cover?.name, body.coverPhotoId),
    owner: AlbumOwner(
      firstName: body.owner.firstName,
      paternalSurname: body.owner.paternalSurname,
      username: body.owner.username,
    ),
  );

  // El detalle y el resumen son tipos distintos del cliente generado, con los
  // mismos campos.
  static Album _album({
    required String id,
    required String name,
    required api.BaseCategory? base,
    required String? custom,
    required String? description,
    required api.Date? start,
    required api.Date? end,
    required api.AlbumRole role,
    required AlbumCover? cover,
    AlbumOwner? owner,
  }) => Album(
    id: id,
    name: name,
    category: base != null
        ? AlbumCategory.base(_byName(AlbumBaseCategory.values, base.name))
        : AlbumCategory.custom(custom ?? ''),
    description: description,
    dates: start == null
        ? null
        : AlbumDates(start.toDateTime(), end?.toDateTime()),
    role: _byName(AlbumRole.values, role.name),
    owner: owner,
    cover: cover,
  );

  // El detalle y el resumen tienen cada uno su enum de portada, con los
  // mismos valores (D98).
  static AlbumCover? _toCover(String? kind, String? photoId) => switch (kind) {
    null => null,
    'upload' => const AlbumCover.upload(),
    'photo' when photoId != null => AlbumCover.photo(photoId),
    _ => throw const ApiError(ApiErrorCode.unknown),
  };

  // Un valor que esta versión de la app no conoce es un error de la API.
  static T _byName<T extends Enum>(List<T> values, String name) =>
      values.where((value) => value.name == name).firstOrNull ??
      (throw const ApiError(ApiErrorCode.unknown));

  static api.BaseCategory? _toBase(AlbumBaseCategory? base) =>
      base == null ? null : api.BaseCategory.valueOf(base.name);

  static api.Date? _toDate(DateTime? date) =>
      date == null ? null : api.Date(date.year, date.month, date.day);
}

final albumsRepositoryProvider = Provider<AlbumsRepository>(
  (ref) => AlbumsRepository(client: ref.watch(memoriesApiProvider)),
);
