import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/descriptions_repository.dart';
import '../../repositories/photo.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'album_texts_view_model.dart';
import 'album_view_model.dart';
import 'text_length.dart';

/// Qué se escribe en "Un texto para el álbum" (P4, design.md §18.4).
sealed class WriteTextTarget {
  const WriteTextTarget(this.albumId);

  final String albumId;

  /// El texto que ya tenía; vacío si es nuevo.
  String get original;
}

/// Un texto suelto nuevo (HU-40).
class NewStandaloneText extends WriteTextTarget {
  const NewStandaloneText(super.albumId);

  @override
  String get original => '';

  @override
  bool operator ==(Object other) =>
      other is NewStandaloneText && other.albumId == albumId;

  @override
  int get hashCode => Object.hash(NewStandaloneText, albumId);
}

/// Corregir un texto suelto propio (HU-43, RN-90).
class EditStandaloneText extends WriteTextTarget {
  const EditStandaloneText(super.albumId, this.text);

  final Description text;

  @override
  String get original => text.text;

  @override
  bool operator ==(Object other) =>
      other is EditStandaloneText &&
      other.albumId == albumId &&
      other.text.id == text.id;

  @override
  int get hashCode => Object.hash(EditStandaloneText, albumId, text.id);
}

/// El texto de una foto: escribirlo, corregirlo o reemplazarlo (HU-42,
/// RN-91). Siempre por `PUT`.
class TextOnPhoto extends WriteTextTarget {
  const TextOnPhoto(super.albumId, this.photo);

  final Photo photo;

  @override
  String get original => photo.description?.text ?? '';

  @override
  bool operator ==(Object other) =>
      other is TextOnPhoto &&
      other.albumId == albumId &&
      other.photo.id == photo.id;

  @override
  int get hashCode => Object.hash(TextOnPhoto, albumId, photo.id);
}

enum WriteTextField { text }

@immutable
class WriteTextState {
  const WriteTextState({
    required this.original,
    required this.text,
    this.status = const FormStatus(),
  });

  final String original;
  final String text;
  final FormStatus<WriteTextField> status;

  /// Hay algo escrito que no está guardado: se pregunta al salir.
  bool get isDirty => text.trim() != original.trim();

  /// De 1 a 2000 sin los bordes y distinto de lo que había (HU-40, HU-43).
  bool get canSave => !status.isSending && isDirty && isValidText(text);

  WriteTextState copyWith({String? text, FormStatus<WriteTextField>? status}) =>
      WriteTextState(
        original: original,
        text: text ?? this.text,
        status: status ?? this.status,
      );
}

const invalidTextMessage = 'Escribe un texto de hasta 2000 caracteres.';
const cannotWriteMessage = 'Ya no puedes escribir en este álbum.';

class WriteTextViewModel extends Notifier<WriteTextState> with SetIfMounted {
  WriteTextViewModel(this._target);

  final WriteTextTarget _target;

  @override
  WriteTextState build() =>
      WriteTextState(original: _target.original, text: _target.original);

  void setText(String text) {
    if (!state.status.isSending) state = state.copyWith(text: text);
  }

  /// Guarda el texto. True si la pantalla se cierra: guardado, o lo que se
  /// corregía ya no está (se avisa y se recarga).
  Future<bool> save() async {
    if (!state.canSave) return false;
    state = state.copyWith(status: const FormStatus.sending());
    final text = state.text.trim();
    final repository = ref.read(descriptionsRepositoryProvider);
    final saved = <Description>[];
    final error = await callApi(() async {
      saved.add(await _send(repository, text));
    }, 'al guardar un texto');
    if (!ref.mounted) return saved.isNotEmpty;
    if (saved.isNotEmpty) {
      _apply(saved.single);
      return true;
    }
    if (error?.code == ApiErrorCode.notFound) {
      _gone();
      return true;
    }
    if (error?.code == ApiErrorCode.albumPermissionDenied) {
      ref.read(albumProvider(_target.albumId).notifier).reload();
    }
    setIfMounted(state.copyWith(status: _failure(error)));
    return false;
  }

  Future<Description> _send(DescriptionsRepository repository, String text) =>
      switch (_target) {
        NewStandaloneText(:final albumId) => repository.write(albumId, text),
        EditStandaloneText(:final albumId, text: final current) =>
          repository.change(albumId, current.id, text),
        TextOnPhoto(:final albumId, :final photo) => repository.setOnPhoto(
          albumId,
          photo.id,
          text,
        ),
      };

  /// Cambia la lista, la foto y el conteo sin volver a pedirlos.
  void _apply(Description saved) {
    final albumId = _target.albumId;
    final notice = ref.read(albumNoticeProvider.notifier);
    switch (_target) {
      case NewStandaloneText():
        ref.read(albumTextsProvider(albumId).notifier).added(saved);
        ref.read(albumProvider(albumId).notifier).changeTextCount(1);
        notice.show(textSavedInAlbumNotice, AlbumNoticePlace.album);
      case EditStandaloneText():
        ref.read(albumTextsProvider(albumId).notifier).replaced(saved);
        notice.show(textChangedNotice, AlbumNoticePlace.album);
      case TextOnPhoto(:final photo):
        ref
            .read(albumPhotosProvider(albumId).notifier)
            .replace(photo.withDescription(saved));
        notice.show(
          photo.description == null
              ? textSavedOnPhotoNotice
              : textChangedNotice,
          AlbumNoticePlace.photo,
        );
    }
  }

  /// 404: el álbum, el texto o la foto ya no están (HU-45).
  void _gone() {
    final albumId = _target.albumId;
    final notice = ref.read(albumNoticeProvider.notifier);
    switch (_target) {
      case NewStandaloneText():
        // El álbum ya no está: al volver, el álbum lo dice (D60).
        ref.read(albumProvider(albumId).notifier).reload();
      case EditStandaloneText():
        notice.show(textGoneNotice, AlbumNoticePlace.album);
        ref.read(albumTextsProvider(albumId).notifier).reload();
      case TextOnPhoto():
        notice.show(photoGoneNotice, AlbumNoticePlace.photo);
        ref.read(albumPhotosProvider(albumId).notifier).reload();
    }
  }

  static FormStatus<WriteTextField> _failure(ApiError? error) =>
      switch (error?.code) {
        ApiErrorCode.invalidDescription || ApiErrorCode.validationError =>
          const FormStatus(errors: {WriteTextField.text: invalidTextMessage}),
        ApiErrorCode.albumPermissionDenied => const FormStatus.failed(
          cannotWriteMessage,
        ),
        _ => FormStatus.failed(
          AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown)),
        ),
      };
}

final writeTextProvider = NotifierProvider.autoDispose
    .family<WriteTextViewModel, WriteTextState, WriteTextTarget>(
      WriteTextViewModel.new,
    );
