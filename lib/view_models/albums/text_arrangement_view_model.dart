import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/descriptions_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_texts_view_model.dart';
import 'album_view_model.dart';
import 'photo_arrangement_view_model.dart' show photoOrderSavedNotice;

/// Va antes del error cuando las fotos sí se guardaron (Pt6: el mensaje
/// dice cuál faltó).
const photosSavedTextsFailed =
    'Las fotos quedaron en su orden nuevo, pero los textos no. ';

const textsChangedWhileArranging =
    'Los textos del álbum cambiaron mientras ordenabas. Vuelve a intentarlo.';
const cannotArrangeTextsNotice =
    'Ya no puedes ordenar los textos de este álbum.';

/// El orden que se está armando en "TEXTOS SUELTOS" (HU-48, RN-94, Pt5 y
/// Pt6 de A5b). Como el de las fotos: se guarda entero de una vez.
@immutable
class TextArrangement {
  const TextArrangement({
    this.draftIds,
    this.isSaving = false,
    this.errorMessage,
  });

  /// Los textos movidos, en su orden nuevo; null si no hay cambios.
  final List<String>? draftIds;
  final bool isSaving;
  final String? errorMessage;

  bool get isDirty => draftIds != null;

  /// Los textos cargados en el orden que se está armando. Los que no están
  /// en el borrador (recién escritos o llegados con "Cargar más") van al
  /// final; los borrados desaparecen.
  List<Description> arrange(List<Description> loaded) {
    final draft = draftIds;
    return draft == null ? loaded : textsOrderedBy(draft, loaded);
  }
}

class TextArrangementViewModel extends Notifier<TextArrangement> {
  TextArrangementViewModel(this._albumId);

  final String _albumId;

  /// Si alguien reordena mientras se piden las páginas, se vuelve a
  /// empezar unas pocas veces antes de mostrar el error.
  static const _maxRestarts = 3;

  @override
  TextArrangement build() => const TextArrangement();

  List<Description> get _loaded =>
      ref.read(albumTextsProvider(_albumId)).value?.items ?? const [];

  /// Lleva el texto de [from] a [to] dentro de lo que se ve. Si queda como
  /// estaba, ya no hay cambios.
  void move(int from, int to) {
    if (state.isSaving) return;
    final loaded = _loaded;
    final texts = state.arrange(loaded);
    final last = texts.length - 1;
    if (from < 0 || from > last || to < 0 || to > last || from == to) return;
    final ids = [for (final text in texts) text.id];
    ids.insert(to, ids.removeAt(from));
    final unchanged = listEquals(ids, [for (final text in loaded) text.id]);
    state = TextArrangement(draftIds: unchanged ? null : ids);
  }

  /// "Descartar": vuelve el orden guardado.
  void discard() {
    if (!state.isSaving) state = const TextArrangement();
  }

  /// Pide todos los textos de nuevo y manda el orden entero: lo movido
  /// primero, y detrás los que no estaban cargados, en su orden. true si
  /// quedó guardado (o no había nada que guardar).
  Future<bool> save({bool announce = true, bool afterPhotos = false}) async {
    final draft = state.draftIds;
    if (draft == null) return true;
    if (state.isSaving) return false;
    state = TextArrangement(draftIds: draft, isSaving: true);
    // Se leen antes del await: después el ViewModel pudo cerrarse.
    final notices = ref.read(albumNoticeProvider.notifier);
    final repository = ref.read(descriptionsRepositoryProvider);
    final texts = ref.read(albumTextsProvider(_albumId).notifier);
    final error = await callApi(() async {
      final all = await _loadAll(repository);
      await repository.arrange(_albumId, _final(draft, all));
    }, 'al guardar el orden de los textos');
    if (!ref.mounted) return error == null;
    if (error == null) {
      if (announce) notices.show(photoOrderSavedNotice, AlbumNoticePlace.album);
      texts.applyOrder(draft);
      state = const TextArrangement();
      return true;
    }
    _fail(draft, error, notices, afterPhotos: afterPhotos);
    return false;
  }

  static List<String> _final(List<String> draft, List<String> all) {
    final existing = all.toSet();
    final moved = draft.where(existing.contains).toList();
    final placed = moved.toSet();
    return [...moved, ...all.where((id) => !placed.contains(id))];
  }

  void _fail(
    List<String> draft,
    ApiError error,
    AlbumNotice notices, {
    required bool afterPhotos,
  }) {
    final prefix = afterPhotos ? photosSavedTextsFailed : '';
    switch (error.code) {
      // Alguien escribió o borró textos entre la carga y el guardado.
      case ApiErrorCode.textOrderOutdated:
        state = TextArrangement(
          draftIds: draft,
          errorMessage: '$prefix$textsChangedWhileArranging',
        );
      // 403: le cambiaron el rol a lector.
      case ApiErrorCode.albumPermissionDenied:
        notices.show(cannotArrangeTextsNotice, AlbumNoticePlace.album);
        ref.invalidate(albumProvider(_albumId));
        _reset();
      // El álbum dice "no disponible".
      case ApiErrorCode.notFound:
        ref.invalidate(albumProvider(_albumId));
        _reset();
      default:
        state = TextArrangement(
          draftIds: draft,
          errorMessage: '$prefix${AuthMessages.general(error)}',
        );
    }
  }

  void _reset() {
    state = const TextArrangement();
    ref.invalidate(albumTextsProvider(_albumId));
  }

  Future<List<String>> _loadAll(DescriptionsRepository repository) async {
    for (var restarts = 0; ; restarts++) {
      try {
        return await _pages(repository);
      } on ApiError catch (error) {
        final moved =
            error.code == ApiErrorCode.textOrderChanged ||
            error.code == ApiErrorCode.invalidCursor;
        if (!moved || restarts >= _maxRestarts) rethrow;
      }
    }
  }

  // Un Set: un texto que llega en dos páginas queda una vez.
  Future<List<String>> _pages(DescriptionsRepository repository) async {
    final ids = <String>{};
    String? cursor;
    do {
      final page = await repository.list(_albumId, cursor: cursor);
      ids.addAll(page.items.map((text) => text.id));
      cursor = page.nextCursor;
    } while (cursor != null);
    return ids.toList();
  }
}

final textArrangementProvider = NotifierProvider.autoDispose
    .family<TextArrangementViewModel, TextArrangement, String>(
      TextArrangementViewModel.new,
    );
