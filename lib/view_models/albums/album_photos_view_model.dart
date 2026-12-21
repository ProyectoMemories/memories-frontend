import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photos_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Fotos de un álbum (HU-18, design.md §12.3), en el orden del álbum: el de
/// llegada si nadie las ordenó (RN-89, design.md §16.2).
@immutable
class PhotoList {
  const PhotoList({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Photo> items;
  final String? nextCursor;
  final bool isLoadingMore;

  /// Falló "Cargar más": las fotos de antes siguen y se puede reintentar.
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  PhotoList copyWith({
    List<Photo>? items,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => PhotoList(
    items: items ?? this.items,
    nextCursor: nextCursor,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

class AlbumPhotosViewModel extends AsyncNotifier<PhotoList> {
  AlbumPhotosViewModel(this._albumId);

  final String _albumId;

  /// Sube en cada build: una página pedida antes de recargar se descarta.
  int _generation = 0;

  @override
  Future<PhotoList> build() async {
    final generation = ++_generation;
    // Al cambiar de cuenta se vuelve a pedir: nunca quedan las fotos de la
    // anterior (RNF-02).
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const PhotoList();
    }
    final page = await ref.read(photosRepositoryProvider).photos(_albumId);
    if (generation != _generation) return const PhotoList();
    return PhotoList(items: page.items, nextCursor: page.nextCursor);
  }

  /// Agrega la página siguiente. Un segundo toque mientras carga no hace nada.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        state.isLoading ||
        state.hasError ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    final generation = _generation;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );
    final repository = ref.read(photosRepositoryProvider);
    PhotoPage? page;
    final error = await callApi(() async {
      page = await repository.photos(_albumId, cursor: current.nextCursor);
    }, 'al cargar más fotos');
    if (!ref.mounted || generation != _generation || state.isLoading) return;
    // El cursor ya no sirve (por ejemplo, se borró esa foto): desde el inicio.
    if (error?.code == ApiErrorCode.invalidCursor) return reload();
    // Alguien guardó otro orden (HU-30): desde el inicio, sin error.
    if (error?.code == ApiErrorCode.photoOrderChanged) return reload();
    final next = page;
    state = AsyncData(
      error != null || next == null
          ? current.copyWith(isLoadingMore: false, loadMoreFailed: true)
          : PhotoList(
              items: _merge(current.items, next.items),
              nextCursor: next.nextCursor,
            ),
    );
  }

  /// Suma las fotos recién subidas al final, como las guarda la API
  /// (HU-32). Si faltan páginas, llegarán con "Cargar más": no se agregan
  /// ahora para no repetirlas.
  void add(List<Photo> photos) {
    // Una subida puede terminar con la cuadrícula ya cerrada: no hay nada
    // que actualizar (y tocar `state` lanzaría un error).
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null || photos.isEmpty || current.hasMore) return;
    state = AsyncData(current.copyWith(items: [...current.items, ...photos]));
  }

  /// Pone la foto editada (HU-24) donde estaba: cambiar la fecha no la
  /// mueve.
  void replace(Photo photo) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: _merge(current.items, [photo])));
  }

  /// Pone las fotos cargadas en el orden recién guardado, sin volver a
  /// pedirlas: así no se ve un momento el orden de antes. Si faltan
  /// páginas, "Cargar más" recibe 409 y vuelve a empezar (HU-31).
  void applyOrder(List<String> ids) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: orderedBy(ids, current.items)));
  }

  /// Quita una foto borrada.
  void remove(String photoId) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final photo in current.items)
            if (photo.id != photoId) photo,
        ],
      ),
    );
  }

  /// "Reintentar", o una foto que ya no está (design.md §12.5).
  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Junta dos listas: una foto que está en las dos queda en su lugar, con
  /// los datos de [incoming]; lo nuevo va al final, como llega de la API.
  List<Photo> _merge(List<Photo> items, List<Photo> incoming) {
    final byId = {for (final photo in incoming) photo.id: photo};
    final merged = [for (final photo in items) byId.remove(photo.id) ?? photo];
    return [...merged, ...byId.values];
  }
}

/// [photos] con las de [ids] primero, en ese orden, y detrás las que no
/// están en [ids], en su orden. Un id que no está en [photos] se salta.
List<Photo> orderedBy(List<String> ids, List<Photo> photos) {
  final byId = {for (final photo in photos) photo.id: photo};
  final first = [for (final id in ids) ?byId.remove(id)];
  return [...first, ...byId.values];
}

final albumPhotosProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumPhotosViewModel, PhotoList, String>(
      AlbumPhotosViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
