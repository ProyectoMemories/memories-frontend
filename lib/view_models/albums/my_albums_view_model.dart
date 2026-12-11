import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Álbumes de Inicio (HU-01, design.md §3).
@immutable
class AlbumList {
  const AlbumList({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Album> items;
  final String? nextCursor;
  final bool isLoadingMore;

  /// Falló "Cargar más": los álbumes de antes siguen y se puede reintentar.
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  /// "MIS ÁLBUMES": los que son míos.
  List<Album> get owned => [
    for (final album in items)
      if (album.isOwner) album,
  ];

  /// "COMPARTIDOS CONMIGO": donde soy editor o lector (desde A3).
  List<Album> get shared => [
    for (final album in items)
      if (!album.isOwner) album,
  ];

  AlbumList copyWith({bool? isLoadingMore, bool? loadMoreFailed}) => AlbumList(
    items: items,
    nextCursor: nextCursor,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

class MyAlbumsViewModel extends AsyncNotifier<AlbumList> {
  /// Sube en cada build (cambio de sesión o recarga): una página de "Cargar
  /// más" pedida antes ya no corresponde y se descarta.
  int _generation = 0;

  @override
  Future<AlbumList> build() async {
    _generation++;
    // Se vuelve a construir cada vez que cambia la sesión: al entrar con otra
    // cuenta se pide de nuevo y nunca quedan los álbumes de la anterior
    // (RNF-02), como myProfileProvider.
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const AlbumList();
    }
    final page = await ref.read(albumsRepositoryProvider).myAlbums();
    return AlbumList(items: page.items, nextCursor: page.nextCursor);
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
    final repository = ref.read(albumsRepositoryProvider);
    AlbumPage? page;
    final error = await callApi(() async {
      page = await repository.myAlbums(cursor: current.nextCursor);
    }, 'al cargar más álbumes');
    // Si mientras tanto se recargó, esta página ya no va.
    if (!ref.mounted || generation != _generation || state.isLoading) return;
    final next = page;
    state = AsyncData(
      error != null || next == null
          ? current.copyWith(loadMoreFailed: true)
          : AlbumList(
              items: [...current.items, ...next.items],
              nextCursor: next.nextCursor,
            ),
    );
  }

  /// Vuelve a pedir desde el principio: "Reintentar" o después de crear,
  /// editar o borrar un álbum.
  void reload() => ref.invalidateSelf();
}

final myAlbumsProvider = AsyncNotifierProvider<MyAlbumsViewModel, AlbumList>(
  MyAlbumsViewModel.new,
  // Sin reintentos solos: "Reintentar" lo decide la persona.
  retry: (_, _) => null,
);
