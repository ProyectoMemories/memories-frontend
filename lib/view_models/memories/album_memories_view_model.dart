import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/memories_repository.dart';
import '../albums/album_view_model.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Cada cuánto se pregunta por las tarjetas que se están generando (P4).
const generatingPollInterval = Duration(seconds: 3);

/// Recuerdos del álbum (HU-01, design.md §6), del más nuevo al más antiguo.
@immutable
class MemoryList {
  const MemoryList({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Memory> items;
  final String? nextCursor;
  final bool isLoadingMore;

  /// Falló "Cargar más": los de antes siguen y se puede reintentar.
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  bool get hasGenerating => items.any((memory) => memory.isGenerating);

  MemoryList copyWith({
    List<Memory>? items,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => MemoryList(
    items: items ?? this.items,
    nextCursor: nextCursor,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

class AlbumMemoriesViewModel extends AsyncNotifier<MemoryList> {
  AlbumMemoriesViewModel(this._albumId);

  final String _albumId;

  /// Sube en cada build: una página pedida antes de recargar se descarta.
  int _generation = 0;
  Timer? _timer;
  bool _polling = false;

  @override
  Future<MemoryList> build() async {
    final generation = ++_generation;
    ref.onDispose(_stopPolling);
    // Al cambiar de cuenta se vuelve a pedir (RNF-02).
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const MemoryList();
    }
    final page = await ref.read(memoriesRepositoryProvider).list(_albumId);
    if (generation != _generation) return const MemoryList();
    final list = MemoryList(items: page.items, nextCursor: page.nextCursor);
    _updatePolling(list);
    return list;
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
    final repository = ref.read(memoriesRepositoryProvider);
    MemoryPage? page;
    final error = await callApi(() async {
      page = await repository.list(_albumId, cursor: current.nextCursor);
    }, 'al cargar más recuerdos');
    if (!ref.mounted || generation != _generation || state.isLoading) return;
    // El cursor ya no sirve (se borró ese recuerdo): desde el inicio.
    if (error?.code == ApiErrorCode.invalidCursor) return reload();
    final next = page;
    _set(
      error != null || next == null
          ? current.copyWith(isLoadingMore: false, loadMoreFailed: true)
          : MemoryList(
              items: _merge(current.items, next.items),
              nextCursor: next.nextCursor,
            ),
    );
  }

  /// Uno recién generado va primero, como lo ordena la API (HU-04).
  void added(Memory memory) => _edit(
    (items) => [
      memory,
      for (final item in items)
        if (item.id != memory.id) item,
    ],
  );

  /// Un recuerdo que cambió de estado queda en su lugar.
  void replaced(Memory memory) {
    final before = state.value?.items.where((item) => item.id == memory.id);
    final wasGenerating = before?.firstOrNull?.isGenerating ?? false;
    _edit(
      (items) => [
        for (final item in items) item.id == memory.id ? memory : item,
      ],
    );
    // "RECUERDOS · N" no cuenta los que fallaron (design §2): el álbum lo
    // vuelve a pedir en vez de adivinar.
    if (wasGenerating && memory.status == MemoryStatus.failed) {
      ref.invalidate(albumProvider(_albumId));
    }
  }

  /// Quita un recuerdo borrado o que ya no está (HU-07).
  void removed(String id) => _edit(
    (items) => [
      for (final item in items)
        if (item.id != id) item,
    ],
  );

  /// "Reintentar".
  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  void _edit(List<Memory> Function(List<Memory> items) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    _set(current.copyWith(items: change(current.items)));
  }

  void _set(MemoryList list) {
    state = AsyncData(list);
    _updatePolling(list);
  }

  /// Corre solo mientras alguno se está generando (P4, riesgo de §10).
  void _updatePolling(MemoryList list) {
    if (!list.hasGenerating) return _stopPolling();
    _timer ??= Timer.periodic(generatingPollInterval, (_) => _poll());
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  /// Pide cada recuerdo que se está generando; no recarga la lista, para no
  /// perder lo traído con "Cargar más".
  Future<void> _poll() async {
    final current = state.value;
    if (_polling || current == null) return;
    _polling = true;
    final repository = ref.read(memoriesRepositoryProvider);
    for (final memory in current.items.where((item) => item.isGenerating)) {
      Memory? fresh;
      final error = await callApi(() async {
        fresh = await repository.get(_albumId, memory.id);
      }, 'al revisar un recuerdo que se genera');
      if (!ref.mounted) return;
      if (fresh case final fresh?) {
        replaced(fresh);
      } else if (error?.code == ApiErrorCode.notFound) {
        removed(memory.id);
      }
      // Un error de red se reintenta en la vuelta siguiente.
    }
    _polling = false;
  }

  /// Uno que está en las dos queda en su lugar con los datos nuevos; lo
  /// nuevo va al final.
  List<Memory> _merge(List<Memory> items, List<Memory> next) {
    final byId = {for (final item in next) item.id: item};
    final merged = [for (final item in items) byId.remove(item.id) ?? item];
    return [...merged, ...byId.values];
  }
}

final albumMemoriesProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumMemoriesViewModel, MemoryList, String>(
      AlbumMemoriesViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
