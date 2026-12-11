import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_view_model.dart';
import 'tag_name.dart';

enum AlbumTagsField { name }

/// Cómo terminó agregar o quitar, para que la hoja sepa qué hacer.
enum TagChange {
  /// Se guardó: la hoja lo anuncia.
  done,

  /// No se guardó: el error queda en el estado.
  failed,

  /// El álbum ya no está disponible (404, D60): la hoja se cierra.
  gone,
}

class AlbumTagsState extends FormStatus<AlbumTagsField> {
  const AlbumTagsState({
    super.isSending,
    super.errors,
    super.errorMessage,
    this.removing,
  });

  /// La etiqueta que se está quitando, para desactivar su ×.
  final String? removing;
}

const invalidTagMessage =
    'Usa solo letras, números y _, sin espacios (hasta $maxTagLength).';
const tooManyTagsMessage =
    'Un álbum puede tener hasta $maxTagsPerAlbum etiquetas.';
const tagRoleChangedMessage =
    'Tu rol en este álbum ya no permite cambiar esta etiqueta.';

/// La hoja "Etiquetas" de un álbum (HU-07, HU-08, design.md §8.2). Las
/// etiquetas que muestra salen de [albumProvider]: un solo lugar con la
/// verdad.
class AlbumTagsViewModel extends Notifier<AlbumTagsState> with SetIfMounted {
  AlbumTagsViewModel(this._albumId);

  final String _albumId;

  @override
  AlbumTagsState build() => const AlbumTagsState();

  bool get _busy => state.isSending || state.removing != null;

  Future<TagChange> add(String text) async {
    if (_busy) return TagChange.failed;
    final name = normalizeTag(text);
    if (!isValidTag(name)) {
      state = const AlbumTagsState(
        errors: {AlbumTagsField.name: invalidTagMessage},
      );
      return TagChange.failed;
    }
    if (_wouldPassLimit(name)) {
      state = const AlbumTagsState(
        errors: {AlbumTagsField.name: tooManyTagsMessage},
      );
      return TagChange.failed;
    }
    state = const AlbumTagsState(isSending: true);
    final repository = ref.read(albumsRepositoryProvider);
    // Se toma antes del await: si la hoja se cierra a mitad, este ViewModel
    // ya no puede leer providers. Si el álbum también se cerró, sus métodos
    // no hacen nada.
    final album = ref.read(albumProvider(_albumId).notifier);
    late List<AlbumTag> tags;
    final error = await callApi(
      () async => tags = await repository.addTag(_albumId, name),
      'al poner una etiqueta',
    );
    if (error != null) return _fail(error, album);
    album.setTags(tags);
    setIfMounted(const AlbumTagsState());
    return TagChange.done;
  }

  /// RN-75: con 10, solo una que ya tiene (la API la acepta sin cambios).
  bool _wouldPassLimit(String name) {
    final tags = ref.read(albumProvider(_albumId)).value?.tags ?? const [];
    return isTagLimitReached(tags) && tags.every((tag) => tag.name != name);
  }

  Future<TagChange> remove(String name) async {
    if (_busy) return TagChange.failed;
    state = AlbumTagsState(removing: name);
    final repository = ref.read(albumsRepositoryProvider);
    final album = ref.read(albumProvider(_albumId).notifier);
    final error = await callApi(
      () => repository.removeTag(_albumId, name),
      'al quitar una etiqueta',
    );
    if (error != null) return _fail(error, album);
    album.removeTag(name);
    setIfMounted(const AlbumTagsState());
    return TagChange.done;
  }

  TagChange _fail(ApiError error, AlbumViewModel album) {
    switch (error.code) {
      case ApiErrorCode.notFound:
        // Al pedirlo de nuevo llega null: el álbum queda "no disponible".
        album.reload();
        setIfMounted(const AlbumTagsState());
        return TagChange.gone;
      case ApiErrorCode.albumPermissionDenied:
        album.reload();
        setIfMounted(const AlbumTagsState(errorMessage: tagRoleChangedMessage));
      case ApiErrorCode.tooManyTags:
        // Otra persona llegó a 10 a la vez: se recarga para verlas.
        album.reload();
        setIfMounted(
          const AlbumTagsState(
            errors: {AlbumTagsField.name: tooManyTagsMessage},
          ),
        );
      case ApiErrorCode.invalidTag || ApiErrorCode.validationError:
        setIfMounted(
          const AlbumTagsState(
            errors: {AlbumTagsField.name: invalidTagMessage},
          ),
        );
      case ApiErrorCode.network:
        setIfMounted(const AlbumTagsState(errorMessage: AuthMessages.network));
      default:
        setIfMounted(
          const AlbumTagsState(
            errorMessage: 'No pudimos guardar el cambio. Inténtalo de nuevo.',
          ),
        );
    }
    return TagChange.failed;
  }
}

final albumTagsViewModelProvider = NotifierProvider.autoDispose
    .family<AlbumTagsViewModel, AlbumTagsState, String>(AlbumTagsViewModel.new);
