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
const cannotArrangeNotice = 'Ya no puedes ordenar las fotos de este álbum.';

/// El orden que se está armando en la cuadrícula del álbum (HU-30, HU-31,
/// D104, design.md §16.3). Se guarda entero de una vez con "Guardar orden".
@immutable
class PhotoArrangement {
  const PhotoArrangement({
    this.draftIds,
    this.isSaving = false,
    this.errorMessage,
  });

  /// Las fotos movidas, en su orden nuevo; null si no hay cambios.
  final List<String>? draftIds;
  final bool isSaving;
  final String? errorMessage;

  bool get isDirty => draftIds != null;

  /// Las fotos cargadas en el orden que se está armando. Las que no están
  /// en el borrador (recién subidas, o llegadas con "Cargar más") van al
  /// final; las borradas desaparecen.
  List<Photo> arrange(List<Photo> loaded) {
    final draft = draftIds;
    return draft == null ? loaded : orderedBy(draft, loaded);
  }
}

class PhotoArrangementViewModel extends Notifier<PhotoArrangement> {
  PhotoArrangementViewModel(this._albumId);

  final String _albumId;

  /// Si alguien reordena mientras se piden las páginas, se vuelve a
  /// empezar unas pocas veces antes de mostrar el error.
  static const _maxRestarts = 3;

  @override
  PhotoArrangement build() => const PhotoArrangement();

  List<Photo> get _loaded =>
      ref.read(albumPhotosProvider(_albumId)).value?.items ?? const [];

  /// Lleva la foto de [from] a [to] dentro de lo que se ve. Si queda como
  /// estaba, ya no hay cambios.
  void move(int from, int to) {
    if (state.isSaving) return;
    final loaded = _loaded;
    final photos = state.arrange(loaded);
    final last = photos.length - 1;
    if (from < 0 || from > last || to < 0 || to > last || from == to) return;
    final ids = [for (final photo in photos) photo.id];
    ids.insert(to, ids.removeAt(from));
    final unchanged = listEquals(ids, [for (final photo in loaded) photo.id]);
    state = PhotoArrangement(draftIds: unchanged ? null : ids);
  }

  /// "Descartar": vuelve el orden guardado.
  void discard() {
    if (!state.isSaving) state = const PhotoArrangement();
  }

  /// Pide todas las fotos de nuevo y manda el orden entero (P2): lo movido
  /// primero, y detrás las que no estaban cargadas, en su orden. true si
  /// quedó guardado (o no había nada que guardar). Sin [announce] no avisa
  /// "Orden guardado.": falta guardar los textos (Pt6 de A5b).
  Future<bool> save({bool announce = true}) async {
    final draft = state.draftIds;
    if (draft == null) return true;
    if (state.isSaving) return false;
    state = PhotoArrangement(draftIds: draft, isSaving: true);
    // Se leen antes del await: después el ViewModel pudo cerrarse.
    final notices = ref.read(albumNoticeProvider.notifier);
    final repository = ref.read(photosRepositoryProvider);
    final photos = ref.read(albumPhotosProvider(_albumId).notifier);
    final error = await callApi(() async {
      final all = await _loadAll(repository);
      await repository.arrange(_albumId, _final(draft, all));
    }, 'al guardar el orden de las fotos');
    if (!ref.mounted) return error == null;
    if (error == null) {
      if (announce) notices.show(photoOrderSavedNotice, AlbumNoticePlace.album);
      photos.applyOrder(draft);
      state = const PhotoArrangement();
      return true;
    }
    _fail(draft, error, notices);
    return false;
  }

  static List<String> _final(List<String> draft, List<String> all) {
    final existing = all.toSet();
    final moved = draft.where(existing.contains).toList();
    final placed = moved.toSet();
    return [...moved, ...all.where((id) => !placed.contains(id))];
  }

  void _fail(List<String> draft, ApiError error, AlbumNotice notices) {
    switch (error.code) {
      // Alguien subió o borró fotos entre la carga y el guardado.
      case ApiErrorCode.photoOrderOutdated:
        state = PhotoArrangement(
          draftIds: draft,
          errorMessage: photosChangedWhileArranging,
        );
      // 403: le cambiaron el rol a lector.
      case ApiErrorCode.albumPermissionDenied:
        notices.show(cannotArrangeNotice, AlbumNoticePlace.album);
        ref.invalidate(albumProvider(_albumId));
        _reset();
      // El álbum dice "no disponible".
      case ApiErrorCode.notFound:
        ref.invalidate(albumProvider(_albumId));
        _reset();
      default:
        state = PhotoArrangement(
          draftIds: draft,
          errorMessage: AuthMessages.general(error),
        );
    }
  }

  void _reset() {
    state = const PhotoArrangement();
    ref.invalidate(albumPhotosProvider(_albumId));
  }

  Future<List<String>> _loadAll(PhotosRepository repository) async {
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

  // Un Set: una foto que llega en dos páginas queda una vez (la API rechaza
  // la lista con repetidas).
  Future<List<String>> _pages(PhotosRepository repository) async {
    final ids = <String>{};
    String? cursor;
    do {
      final page = await repository.photos(_albumId, cursor: cursor);
      ids.addAll(page.items.map((photo) => photo.id));
      cursor = page.nextCursor;
    } while (cursor != null);
    return ids.toList();
  }
}

final photoArrangementProvider = NotifierProvider.autoDispose
    .family<PhotoArrangementViewModel, PhotoArrangement, String>(
      PhotoArrangementViewModel.new,
    );
