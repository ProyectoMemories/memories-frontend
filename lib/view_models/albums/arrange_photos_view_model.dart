import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photos_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'album_view_model.dart';

const photoOrderSavedNotice = 'Orden guardado.';
const photosChangedWhileArranging =
    'Las fotos del álbum cambiaron mientras ordenabas. Vuelve a intentarlo.';
const ownerChangedOrderNotice = 'El dueño cambió el orden del álbum.';

/// Por qué se cierra "Ordenar fotos" sola.
enum ArrangeOutcome { saved, orderChanged, gone }

@immutable
class ArrangeState {
  const ArrangeState({
    required this.photos,
    required this.savedIds,
    this.isSaving = false,
    this.errorMessage,
    this.outcome,
    this.selectedId,
  });

  /// En el orden que se está armando.
  final List<Photo> photos;

  /// El orden que tenía al abrir: para saber si hay cambios.
  final List<String> savedIds;
  final bool isSaving;
  final String? errorMessage;

  /// No null: la pantalla vuelve al álbum.
  final ArrangeOutcome? outcome;

  /// La foto tocada para moverla con "Mover antes" y "Mover después": la
  /// forma de ordenar sin arrastrar (WCAG 2.5.7, design.md §16.6).
  final String? selectedId;

  /// Dónde está la foto elegida; null si no hay.
  int? get selectedIndex {
    final index = ids.indexOf(selectedId ?? '');
    return index < 0 ? null : index;
  }

  List<String> get ids => [for (final photo in photos) photo.id];

  bool get isDirty => !listEquals(ids, savedIds);

  ArrangeState copyWith({
    List<Photo>? photos,
    bool? isSaving,
    String? errorMessage,
    ArrangeOutcome? outcome,
    ({String? value})? selected,
  }) => ArrangeState(
    photos: photos ?? this.photos,
    savedIds: savedIds,
    isSaving: isSaving ?? this.isSaving,
    errorMessage: errorMessage,
    outcome: outcome ?? this.outcome,
    selectedId: selected == null ? selectedId : selected.value,
  );
}

/// "Ordenar fotos" (HU-30, RN-88, design.md §16.2): todas las fotos del
/// álbum, moverlas y guardar el orden entero de una vez.
class ArrangePhotosViewModel extends AsyncNotifier<ArrangeState> {
  ArrangePhotosViewModel(this._albumId);

  final String _albumId;

  /// El aviso de por qué se volvió a cargar (409), para mostrarlo después.
  String? _reloadMessage;

  /// Si alguien reordena mientras se cargan las páginas, se vuelve a empezar
  /// unas pocas veces antes de mostrar el error.
  static const _maxRestarts = 3;

  @override
  Future<ArrangeState> build() async {
    final photos = await _loadAll();
    // Se borra solo si la carga salió bien: si falla, sale en la siguiente.
    final message = _reloadMessage;
    _reloadMessage = null;
    return ArrangeState(
      photos: photos,
      savedIds: [for (final photo in photos) photo.id],
      errorMessage: message,
    );
  }

  Future<List<Photo>> _loadAll() async {
    final repository = ref.read(photosRepositoryProvider);
    for (var restarts = 0; ; restarts++) {
      try {
        return await _pages(repository);
      } on ApiError catch (error) {
        final moved =
            error.code == ApiErrorCode.photoOrderChanged ||
            error.code == ApiErrorCode.invalidCursor;
        if (!moved || restarts >= _maxRestarts) rethrow;
      }
    }
  }

  // Una foto que llega en dos páginas (se movió mientras se pedían) queda
  // una sola vez: la API rechaza la lista con repetidas.
  Future<List<Photo>> _pages(PhotosRepository repository) async {
    final byId = <String, Photo>{};
    String? cursor;
    do {
      final page = await repository.photos(_albumId, cursor: cursor);
      for (final photo in page.items) {
        byId.putIfAbsent(photo.id, () => photo);
      }
      cursor = page.nextCursor;
    } while (cursor != null);
    return byId.values.toList();
  }

  /// Lleva la foto de [from] a [to] (las demás se corren).
  void move(int from, int to) {
    final current = state.value;
    if (current == null || current.isSaving) return;
    final last = current.photos.length - 1;
    if (from < 0 || from > last || to < 0 || to > last || from == to) return;
    final photos = [...current.photos];
    photos.insert(to, photos.removeAt(from));
    state = AsyncData(current.copyWith(photos: photos));
  }

  /// "Mover antes" y "Mover después" (P4). En el borde no hace nada.
  void moveBefore(int index) => move(index, index - 1);

  void moveAfter(int index) => move(index, index + 1);

  /// Elige la foto para moverla con los botones; tocarla otra vez la suelta.
  void select(String photoId) {
    final current = state.value;
    if (current == null || current.isSaving) return;
    final again = current.selectedId == photoId;
    state = AsyncData(
      current.copyWith(selected: (value: again ? null : photoId)),
    );
  }

  /// Mueve la foto elegida un lugar ([delta] -1 o 1). Devuelve su lugar
  /// nuevo, o null si no se movió.
  int? moveSelected(int delta) {
    final index = state.value?.selectedIndex;
    if (index == null) return null;
    move(index, index + delta);
    final moved = state.value?.selectedIndex;
    return moved == index ? null : moved;
  }

  /// Guarda el orden. Sin cambios no llama a la API.
  Future<void> save() async {
    final current = state.value;
    if (current == null || current.isSaving || !current.isDirty) return;
    state = AsyncData(current.copyWith(isSaving: true));
    // Se leen antes del await: después el ViewModel pudo cerrarse.
    final notices = ref.read(albumNoticeProvider.notifier);
    final error = await callApi(
      () => ref.read(photosRepositoryProvider).arrange(_albumId, current.ids),
      'al guardar el orden de las fotos',
    );
    if (!ref.mounted) return;
    if (error == null) {
      notices.show(photoOrderSavedNotice, AlbumNoticePlace.album);
      _refreshAlbum();
      state = AsyncData(current.copyWith(outcome: ArrangeOutcome.saved));
      return;
    }
    _fail(current, error, notices);
  }

  void _fail(ArrangeState current, ApiError error, AlbumNotice notices) {
    switch (error.code) {
      case ApiErrorCode.photoOrderOutdated:
        _reloadMessage = photosChangedWhileArranging;
        // Sin "guardando": mientras recarga (o si falla) se puede salir.
        state = AsyncData(current);
        ref.invalidateSelf();
      // 403: el dueño sacó el álbum de "Personalizado" (P5) o cambió el rol.
      case ApiErrorCode.albumPermissionDenied:
        notices.show(ownerChangedOrderNotice, AlbumNoticePlace.album);
        _refreshAlbum();
        state = AsyncData(
          current.copyWith(outcome: ArrangeOutcome.orderChanged),
        );
      case ApiErrorCode.notFound:
        _refreshAlbum();
        state = AsyncData(current.copyWith(outcome: ArrangeOutcome.gone));
      default:
        state = AsyncData(
          current.copyWith(errorMessage: AuthMessages.general(error)),
        );
    }
  }

  // Si el álbum ya estaba en "Personalizado", su modo no cambia y la
  // cuadrícula no se recargaría sola.
  void _refreshAlbum() => ref
    ..invalidate(albumProvider(_albumId))
    ..invalidate(albumPhotosProvider(_albumId));
}

final arrangePhotosProvider = AsyncNotifierProvider.autoDispose
    .family<ArrangePhotosViewModel, ArrangeState, String>(
      ArrangePhotosViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
