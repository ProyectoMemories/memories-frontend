import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photos_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Fotos de un álbum (HU-18, design.md §12.3), en el orden de la API: de la
/// fecha más nueva a la más vieja.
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
    _generation++;
    // Al cambiar de cuenta se vuelve a pedir: nunca quedan las fotos de la
    // anterior (RNF-02).
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const PhotoList();
    }
    final page = await ref.read(photosRepositoryProvider).photos(_albumId);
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

  /// Suma las fotos recién subidas en su lugar, sin volver a pedir todo. Si
  /// alguna va después de la última cargada y hay más páginas, llegará con
  /// "Cargar más": no se agrega ahora para no repetirla.
  void add(List<Photo> photos) {
    // Una subida puede terminar con la cuadrícula ya cerrada: no hay nada
    // que actualizar (y tocar `state` lanzaría un error).
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null || photos.isEmpty) return;
    final last = current.items.lastOrNull;
    final fits = [
      for (final photo in photos)
        if (!current.hasMore || last == null || _compare(photo, last) <= 0)
          photo,
    ];
    final items = [...current.items, ...fits]..sort(_compare);
    state = AsyncData(current.copyWith(items: items));
  }

  /// Pone la foto editada (HU-24) en su lugar según su fecha nueva. Se queda
  /// en la lista aunque ahora vaya después de la última cargada, para que
  /// "Foto" la siga mostrando; "Cargar más" no la repite (`_merge`).
  void replace(Photo photo) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: _merge(current.items, [photo])));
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

  /// Junta dos listas en el orden de la API; una foto que está en las dos
  /// queda una vez, con los datos de [incoming].
  static List<Photo> _merge(List<Photo> items, List<Photo> incoming) {
    final ids = {for (final photo in incoming) photo.id};
    return [
      for (final photo in items)
        if (!ids.contains(photo.id)) photo,
      ...incoming,
    ]..sort(_compare);
  }

  // El mismo orden que la API: fecha (enero y día 1 si no se saben), subida
  // e id, de
  // más nuevo a más viejo. Negativo si [a] va antes.
  static int _compare(Photo a, Photo b) {
    final byDate = _day(b).compareTo(_day(a));
    if (byDate != 0) return byDate;
    final byUpload = b.createdAt.compareTo(a.createdAt);
    return byUpload != 0 ? byUpload : b.id.compareTo(a.id);
  }

  static DateTime _day(Photo photo) {
    final date = photo.takenOn;
    return DateTime.utc(date.year, date.month ?? 1, date.day ?? 1);
  }
}

final albumPhotosProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumPhotosViewModel, PhotoList, String>(
      AlbumPhotosViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
