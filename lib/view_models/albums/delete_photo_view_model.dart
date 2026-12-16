import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/api_error.dart';
import '../../repositories/photos_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'album_view_model.dart';
import 'my_albums_view_model.dart';

/// La hoja no tiene campos: solo el botón y su mensaje.
enum DeletePhotoField { none }

typedef DeletePhotoState = FormStatus<DeletePhotoField>;

const deletePhotoDeniedMessage = 'Solo puedes borrar las fotos que subiste.';

/// "¿Borrar esta foto del álbum?" (HU-19, RN-54, design.md §12.3).
class DeletePhotoViewModel extends Notifier<DeletePhotoState>
    with SetIfMounted {
  @override
  DeletePhotoState build() => const DeletePhotoState();

  /// Borra la foto; true si ya no está (también si alguien la borró antes).
  Future<bool> delete(Album album, Photo photo) async {
    if (state.isSending) return false;
    state = const DeletePhotoState.sending();
    final repository = ref.read(photosRepositoryProvider);
    final error = await callApi(
      () => repository.delete(album.id, photo.id),
      'al borrar una foto',
    );
    if (error != null) {
      setIfMounted(DeletePhotoState.failed(_message(error)));
      return false;
    }
    ref
        .read(albumNoticeProvider.notifier)
        .show(photoDeletedNotice, AlbumNoticePlace.album);
    if (!ref.mounted) return true;
    ref.read(albumPhotosProvider(album.id).notifier).remove(photo.id);
    // Era la portada: el álbum y la tarjeta de Inicio quedan sin ella.
    if (album.cover?.photoId == photo.id) {
      ref
        ..invalidate(albumProvider(album.id))
        ..invalidate(myAlbumsProvider);
    }
    setIfMounted(const DeletePhotoState());
    return true;
  }

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.albumPermissionDenied => deletePhotoDeniedMessage,
    _ => AuthMessages.general(error),
  };
}

final deletePhotoProvider =
    NotifierProvider.autoDispose<DeletePhotoViewModel, DeletePhotoState>(
      DeletePhotoViewModel.new,
    );
