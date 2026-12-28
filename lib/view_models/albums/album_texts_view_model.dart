import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/descriptions_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Textos sueltos del álbum (HU-41, design.md §18.4), del más reciente al
/// más antiguo.
@immutable
class TextList {
  const TextList({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Description> items;
  final String? nextCursor;
  final bool isLoadingMore;

  /// Falló "Cargar más": los de antes siguen y se puede reintentar.
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  TextList copyWith({
    List<Description>? items,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => TextList(
    items: items ?? this.items,
    nextCursor: nextCursor,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

class AlbumTextsViewModel extends AsyncNotifier<TextList> {
  AlbumTextsViewModel(this._albumId);

  final String _albumId;

  /// Sube en cada build: una página pedida antes de recargar se descarta.
  int _generation = 0;

  @override
  Future<TextList> build() async {
    final generation = ++_generation;
    // Al cambiar de cuenta se vuelve a pedir (RNF-02).
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const TextList();
    }
    final page = await ref.read(descriptionsRepositoryProvider).list(_albumId);
    if (generation != _generation) return const TextList();
    return TextList(items: page.items, nextCursor: page.nextCursor);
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
    final repository = ref.read(descriptionsRepositoryProvider);
    DescriptionPage? page;
    final error = await callApi(() async {
      page = await repository.list(_albumId, cursor: current.nextCursor);
    }, 'al cargar más textos');
    if (!ref.mounted || generation != _generation || state.isLoading) return;
    // El cursor ya no sirve (se borró ese texto): desde el inicio.
    if (error?.code == ApiErrorCode.invalidCursor) return reload();
    final next = page;
    state = AsyncData(
      error != null || next == null
          ? current.copyWith(isLoadingMore: false, loadMoreFailed: true)
          : TextList(
              items: _merge(current.items, next.items),
              nextCursor: next.nextCursor,
            ),
    );
  }

  /// Un texto recién escrito va primero, como lo ordena la API (HU-40).
  void added(Description text) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          text,
          for (final item in current.items)
            if (item.id != text.id) item,
        ],
      ),
    );
  }

  /// Un texto corregido queda en su lugar (HU-43).
  void replaced(Description text) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items) item.id == text.id ? text : item,
        ],
      ),
    );
  }

  /// Quita un texto borrado (HU-44).
  void removed(String id) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id != id) item,
        ],
      ),
    );
  }

  /// "Reintentar", o un texto que ya no está (HU-45).
  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Uno que está en las dos queda en su lugar con los datos nuevos; lo
  /// nuevo va al final.
  List<Description> _merge(List<Description> items, List<Description> next) {
    final byId = {for (final item in next) item.id: item};
    final merged = [for (final item in items) byId.remove(item.id) ?? item];
    return [...merged, ...byId.values];
  }
}

final albumTextsProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumTextsViewModel, TextList, String>(
      AlbumTextsViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
