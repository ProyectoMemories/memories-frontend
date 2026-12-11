import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'my_albums_view_model.dart';

/// Lo escrito confirma el borrado si es el nombre del álbum, sin importar
/// mayúsculas ni espacios a los lados (HU-05), como `confirmsUsername`.
bool confirmsAlbumName(String typed, String name) =>
    typed.trim().toLowerCase() == name.trim().toLowerCase();

/// La hoja no tiene campos con error: solo el botón y su mensaje.
enum DeleteAlbumField { name }

typedef DeleteAlbumState = FormStatus<DeleteAlbumField>;

/// "¿Borrar …?" (HU-05, design.md §3).
class DeleteAlbumViewModel extends Notifier<DeleteAlbumState>
    with SetIfMounted {
  @override
  DeleteAlbumState build() => const DeleteAlbumState();

  /// Borra el álbum; true si quedó borrado (también si ya no existía).
  Future<bool> delete(Album album) async {
    if (state.isSending) return false;
    state = const DeleteAlbumState.sending();
    final repository = ref.read(albumsRepositoryProvider);
    final error = await callApi(
      () => repository.delete(album.id),
      'al borrar el álbum',
    );
    if (error != null) {
      setIfMounted(DeleteAlbumState.failed(_message(error)));
      return false;
    }
    // albumProvider no se invalida: el álbum sigue montado bajo la hoja y
    // pedirlo de nuevo daría 404 y un parpadeo de "no disponible"; al salir
    // de la ruta se descarta solo (autoDispose).
    ref.invalidate(myAlbumsProvider);
    ref
        .read(albumNoticeProvider.notifier)
        .show(albumDeletedNotice, AlbumNoticePlace.home);
    setIfMounted(const DeleteAlbumState());
    return true;
  }
}

String _message(ApiError error) => switch (error.code) {
  ApiErrorCode.albumPermissionDenied =>
    'Solo el dueño puede borrar este álbum.',
  ApiErrorCode.network => AuthMessages.network,
  _ => 'No pudimos borrar el álbum. Inténtalo de nuevo.',
};

final deleteAlbumViewModelProvider =
    NotifierProvider.autoDispose<DeleteAlbumViewModel, DeleteAlbumState>(
      DeleteAlbumViewModel.new,
    );
