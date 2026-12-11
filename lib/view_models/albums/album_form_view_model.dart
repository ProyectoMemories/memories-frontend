import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_input.dart';
import 'album_notice.dart';
import 'album_view_model.dart';
import 'my_albums_view_model.dart';

export 'album_input.dart';

enum AlbumField { name, category, customCategory, dateStart, dateEnd }

/// Resultado de "Guardar cambios". [gone]: el álbum ya no existe o ya no
/// tengo acceso (404); la pantalla del álbum lo muestra.
enum EditAlbumResult { failed, unchanged, saved, gone }

typedef AlbumFormState = FormStatus<AlbumField>;

/// "Nuevo álbum" y "Editar álbum" (HU-02 y HU-04, design.md §3).
class AlbumFormViewModel extends Notifier<AlbumFormState> with SetIfMounted {
  @override
  AlbumFormState build() => const AlbumFormState();

  /// Crea el álbum y lo devuelve; null si algo falló (el estado dice qué).
  Future<Album?> create(AlbumInput input) async {
    if (!_startSending(input)) return null;
    final repository = ref.read(albumsRepositoryProvider);
    Album? created;
    final error = await callApi(() async {
      created = await repository.create(
        AlbumDraft(
          name: input.name.trim(),
          category: input.category!,
          description: input.cleanDescription,
          dates: input.dates,
        ),
      );
    }, 'al crear el álbum');
    final album = created;
    if (error != null || album == null) {
      setIfMounted(_errorState(error ?? const ApiError(ApiErrorCode.unknown)));
      return null;
    }
    _done(album.id, albumCreatedNotice);
    return album;
  }

  /// Guarda lo que cambió respecto de [original] (HU-04).
  Future<EditAlbumResult> save(Album original, AlbumInput input) async {
    if (state.isSending || !_valid(input)) return EditAlbumResult.failed;
    final changes = _changesFrom(original, input);
    if (changes.isEmpty) return EditAlbumResult.unchanged;
    state = const AlbumFormState.sending();
    final repository = ref.read(albumsRepositoryProvider);
    final error = await callApi(
      () => repository.update(original.id, changes),
      'al guardar el álbum',
    );
    if (error?.code == ApiErrorCode.notFound) {
      _refresh(original.id);
      setIfMounted(const AlbumFormState());
      return EditAlbumResult.gone;
    }
    if (error != null) {
      setIfMounted(_errorState(error));
      return EditAlbumResult.failed;
    }
    _done(original.id, albumUpdatedNotice);
    return EditAlbumResult.saved;
  }

  bool _startSending(AlbumInput input) {
    if (state.isSending || !_valid(input)) return false;
    state = const AlbumFormState.sending();
    return true;
  }

  bool _valid(AlbumInput input) {
    final errors = validateAlbum(input);
    if (errors.isEmpty) return true;
    state = AlbumFormState(errors: errors);
    return false;
  }

  void _done(String albumId, String notice) {
    _refresh(albumId);
    ref.read(albumNoticeProvider.notifier).show(notice, AlbumNoticePlace.album);
    setIfMounted(const AlbumFormState());
  }

  /// Inicio y el álbum vuelven a pedir sus datos.
  void _refresh(String albumId) {
    ref
      ..invalidate(myAlbumsProvider)
      ..invalidate(albumProvider(albumId));
  }

  static AlbumChanges _changesFrom(Album original, AlbumInput input) {
    // Se compara contra el original limpiado igual que lo escrito: si vino
    // con espacios (creado desde /docs), guardar sin tocar nada no envía nada.
    final before = AlbumInput.fromAlbum(original);
    final name = input.name.trim();
    final category = input.category;
    final description = input.cleanDescription;
    final dates = input.dates;
    return AlbumChanges(
      name: name == before.name.trim() ? null : name,
      category: category == before.category ? null : category,
      description: description == before.cleanDescription
          ? null
          : (value: description),
      dates: dates == before.dates ? null : (value: dates),
    );
  }

  static AlbumFormState _errorState(ApiError error) => switch (error.code) {
    ApiErrorCode.albumNameTaken => const AlbumFormState(
      errors: {AlbumField.name: 'Ya tienes un álbum con ese nombre.'},
    ),
    ApiErrorCode.albumPermissionDenied => const AlbumFormState.failed(
      'Solo el dueño puede cambiar este álbum.',
    ),
    // La app revisa lo mismo antes de enviar: llega solo si las reglas
    // cambiaron en la API.
    ApiErrorCode.validationError => const AlbumFormState.failed(
      'Revisa los datos del álbum.',
    ),
    _ => AlbumFormState.failed(AuthMessages.general(error)),
  };
}

/// Lo que falta o está mal, con los textos de HU-02. Los largos máximos los
/// pone cada campo (no deja escribir más).
Map<AlbumField, String> validateAlbum(AlbumInput input) {
  final start = input.dateStart;
  final end = input.dateEnd;
  final mode = input.dateMode;
  return {
    if (input.name.trim().isEmpty)
      AlbumField.name: 'Escribe el nombre del álbum.',
    if (!input.isCustomCategory && input.baseCategory == null)
      AlbumField.category: 'Elige una categoría.',
    if (input.isCustomCategory && input.customCategory.trim().isEmpty)
      AlbumField.customCategory: 'Escribe el nombre de la categoría.',
    if (mode == AlbumDateMode.day && start == null)
      AlbumField.dateStart: 'Elige el día.',
    if (mode == AlbumDateMode.range && start == null)
      AlbumField.dateStart: 'Elige desde cuándo.',
    if (mode == AlbumDateMode.range && end == null)
      AlbumField.dateEnd: 'Elige hasta cuándo.',
    if (mode == AlbumDateMode.range &&
        start != null &&
        end != null &&
        end.isBefore(start))
      AlbumField.dateEnd: 'No puede ser antes de la fecha de inicio.',
  };
}

final albumFormViewModelProvider =
    NotifierProvider.autoDispose<AlbumFormViewModel, AlbumFormState>(
      AlbumFormViewModel.new,
    );
