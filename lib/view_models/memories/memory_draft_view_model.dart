import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/memories_repository.dart';
import '../../repositories/photos_repository.dart';
import '../albums/album_photos_view_model.dart';
import '../albums/album_texts_view_model.dart';
import '../albums/album_view_model.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_memories_view_model.dart';
import 'memory_draft.dart';

export 'memory_draft.dart';

const tooManyMemoriesMessage =
    'Llegaste al máximo de recuerdos de tu cuenta. Elimina uno para generar '
    'otro.';
const memoryChangedMessage =
    'Algo de lo que elegiste cambió en el álbum. Revisa la selección y vuelve '
    'a intentarlo.';
const cannotGenerateMessage = 'Ya no puedes generar recuerdos en este álbum.';
const albumGoneMessage = 'Este álbum ya no está disponible.';

/// "Generar recuerdo", pasos 1 y 2 (HU-02 a HU-04, design.md §6). El estado
/// vive mientras la pantalla está abierta: volver al paso 1 no lo pierde.
class MemoryDraftViewModel extends Notifier<MemoryDraft> with SetIfMounted {
  MemoryDraftViewModel(this._albumId);

  final String _albumId;

  @override
  MemoryDraft build() => const MemoryDraft();

  /// Elige o suelta una foto. Entra con su texto si tiene (P3).
  void togglePhoto(Photo photo) {
    if (state.isSending) return;
    if (state.numberOf(photo.id) != null) return _remove(photo.id);
    if (state.isFull) {
      state = state.copyWith(photoLimitReached: true);
      return;
    }
    _add(DraftPhoto(photo, withText: photo.description != null));
  }

  void toggleText(Description text) {
    if (state.isSending) return;
    if (state.numberOf(text.id) != null) return _remove(text.id);
    _add(DraftText(text));
  }

  void next() {
    if (state.isEmpty) return;
    state = state.copyWith(step: DraftStep.order);
  }

  void back() => state = state.copyWith(step: DraftStep.choose);

  void setTitle(String title) => state = state.copyWith(title: title);

  /// Lleva la foto de [from] a [to], su lugar final entre las fotos (como
  /// `onReorderItem`). Los textos no se mueven (D110).
  void movePhoto(int from, int to) => _moveWithin<DraftPhoto>(from, to);

  /// Lo mismo con los textos sueltos, entre ellos.
  void moveText(int from, int to) => _moveWithin<DraftText>(from, to);

  void _moveWithin<T extends DraftEntry>(int from, int to) {
    if (state.isSending || from == to) return;
    final group = state.entries.whereType<T>().toList();
    group.insert(to, group.removeAt(from));
    final moved = group.iterator;
    // Cada lugar del grupo recibe el siguiente en el orden nuevo.
    state = state.copyWith(
      entries: [
        for (final entry in state.entries)
          if (entry is T) (moved..moveNext()).current else entry,
      ],
    );
  }

  /// "Quitar texto" y "Poner texto" (P3). Solo si la foto tiene uno.
  void setWithText(String photoId, {required bool withText}) {
    if (state.isSending) return;
    state = state.copyWith(
      entries: [
        for (final entry in state.entries)
          entry is DraftPhoto &&
                  entry.id == photoId &&
                  entry.photo.description != null
              ? DraftPhoto(entry.photo, withText: withText)
              : entry,
      ],
    );
  }

  /// Genera el recuerdo. Devuelve el recuerdo "generándose" para abrir
  /// "Armando tu recuerdo", o null con el error en el estado.
  Future<Memory?> generate() async {
    if (!state.canGenerate) return null;
    state = state.copyWith(isSending: true);
    // Se leen antes del await: la pantalla puede cerrarse mientras responde.
    final repository = ref.read(memoriesRepositoryProvider);
    final memories = ref.read(albumMemoriesProvider(_albumId).notifier);
    final album = ref.read(albumProvider(_albumId).notifier);
    Memory? memory;
    final error = await callApi(() async {
      memory = await repository.generate(_albumId, state.title.trim(), [
        for (final entry in state.entries) entry.toItem(),
      ]);
    }, 'al generar un recuerdo');
    if (memory case final memory?) {
      memories.added(memory);
      album.changeMemoryCount(1);
      return memory;
    }
    setIfMounted(state.copyWith(errorMessage: _messageFor(error)));
    if (error?.code == ApiErrorCode.invalidMemory) await _refreshChoices();
    if (error?.code == ApiErrorCode.albumPermissionDenied) album.reload();
    return null;
  }

  static String _messageFor(ApiError? error) => switch (error?.code) {
    ApiErrorCode.tooManyMemories => tooManyMemoriesMessage,
    ApiErrorCode.invalidMemory => memoryChangedMessage,
    ApiErrorCode.albumPermissionDenied => cannotGenerateMessage,
    ApiErrorCode.notFound => albumGoneMessage,
    _ => AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown)),
  };

  /// Vuelve a pedir fotos y textos y pone al día lo elegido: el texto de cada
  /// foto y, si la lista ya está entera, quita lo que no está.
  Future<void> _refreshChoices() async {
    final photosFuture = ref.refresh(albumPhotosProvider(_albumId).future);
    final textsFuture = ref.refresh(albumTextsProvider(_albumId).future);
    try {
      final (photos, texts) = await (photosFuture, textsFuture).wait;
      if (!ref.mounted) return;
      final photoById = {for (final photo in photos.items) photo.id: photo};
      final textIds = {for (final text in texts.items) text.id};
      state = state.copyWith(
        errorMessage: state.errorMessage,
        entries: [
          for (final entry in state.entries)
            ?_refreshed(entry, photoById, textIds, photos, texts),
        ],
      );
    } on ParallelWaitError<dynamic, dynamic> {
      // Sin red: la selección queda como estaba y el mensaje lo dice.
    }
  }

  static DraftEntry? _refreshed(
    DraftEntry entry,
    Map<String, Photo> photoById,
    Set<String> textIds,
    PhotoList photos,
    TextList texts,
  ) => switch (entry) {
    DraftPhoto(:final id, :final withText) => switch (photoById[id]) {
      final photo? => DraftPhoto(
        photo,
        withText: withText && photo.description != null,
      ),
      null => photos.hasMore ? entry : null,
    },
    DraftText(:final id) =>
      textIds.contains(id) || texts.hasMore ? entry : null,
  };

  void _add(DraftEntry entry) =>
      state = state.copyWith(entries: [...state.entries, entry]);

  void _remove(String id) => state = state.copyWith(
    entries: [
      for (final entry in state.entries)
        if (entry.id != id) entry,
    ],
  );
}

final memoryDraftProvider = NotifierProvider.autoDispose
    .family<MemoryDraftViewModel, MemoryDraft, String>(
      MemoryDraftViewModel.new,
    );
