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

/// La hoja no tiene campos: solo el botón y su mensaje.
enum DeleteTextField { none }

typedef DeleteTextState = FormStatus<DeleteTextField>;

const deleteTextDeniedMessage = 'Solo puedes borrar los textos que escribiste.';

/// "¿Borrar este texto?" (HU-44, RN-54, design.md §18.4).
class DeleteTextViewModel extends Notifier<DeleteTextState> with SetIfMounted {
  @override
  DeleteTextState build() => const DeleteTextState();

  /// Borra [text], suelto o de [photo]. True si ya no está: también si
  /// alguien lo borró antes (404), y entonces se recarga lo que se ve.
  Future<bool> delete(String albumId, Description text, {Photo? photo}) async {
    if (state.isSending) return false;
    state = const DeleteTextState.sending();
    final repository = ref.read(descriptionsRepositoryProvider);
    final error = await callApi(
      () => repository.delete(albumId, text.id),
      'al borrar un texto',
    );
    if (error != null && error.code != ApiErrorCode.notFound) {
      setIfMounted(DeleteTextState.failed(_message(error)));
      return false;
    }
    final place = photo == null
        ? AlbumNoticePlace.album
        : AlbumNoticePlace.photo;
    ref.read(albumNoticeProvider.notifier).show(textDeletedNotice, place);
    if (!ref.mounted) return true;
    if (error != null) {
      _reload(albumId, photo);
    } else if (photo != null) {
      ref
          .read(albumPhotosProvider(albumId).notifier)
          .replace(photo.withDescription(null));
    } else {
      ref.read(albumTextsProvider(albumId).notifier).removed(text.id);
      ref.read(albumProvider(albumId).notifier).changeTextCount(-1);
    }
    setIfMounted(const DeleteTextState());
    return true;
  }

  // Ya no estaba: lo que se ve puede estar viejo en más de una cosa.
  void _reload(String albumId, Photo? photo) {
    if (photo != null) {
      ref.read(albumPhotosProvider(albumId).notifier).reload();
      return;
    }
    ref.read(albumTextsProvider(albumId).notifier).reload();
    ref.read(albumProvider(albumId).notifier).reload();
  }

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.albumPermissionDenied => deleteTextDeniedMessage,
    _ => AuthMessages.general(error),
  };
}

final deleteTextProvider =
    NotifierProvider.autoDispose<DeleteTextViewModel, DeleteTextState>(
      DeleteTextViewModel.new,
    );
