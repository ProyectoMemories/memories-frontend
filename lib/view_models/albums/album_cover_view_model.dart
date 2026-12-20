import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photo_picker.dart';
import '../../repositories/photos_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'album_view_model.dart';
import 'my_albums_view_model.dart';
import 'upload_photos_state.dart' show UploadProblem, rejectedPhotosNotice;

/// La hoja "Portada" no tiene campos: solo los botones y su mensaje.
enum AlbumCoverField { none }

typedef AlbumCoverState = FormStatus<AlbumCoverField>;

const coverDeniedMessage = 'Solo el dueño puede cambiar la portada.';

/// Elegir, subir o quitar la portada (HU-20, RN-23, D98, design.md §12.3).
/// Solo el dueño ve estas acciones; decide la API.
class AlbumCoverViewModel extends Notifier<AlbumCoverState> with SetIfMounted {
  AlbumCoverViewModel(this._albumId);

  final String _albumId;

  @override
  AlbumCoverState build() => const AlbumCoverState();

  /// Pone una foto del álbum de portada. [place] es dónde se ve el aviso:
  /// el álbum, o la foto abierta si se eligió desde "Foto".
  Future<bool> choose(
    String photoId, {
    AlbumNoticePlace place = AlbumNoticePlace.album,
  }) => _change(
    () => ref.read(photosRepositoryProvider).setCover(_albumId, photoId),
    coverUpdatedNotice,
    place,
  );

  /// Abre la galería y sube la imagen; no se suma a las fotos (RN-23).
  /// false si la persona cancela o falla.
  Future<bool> upload() async {
    if (state.isSending) return false;
    final pick = await ref.read(photoPickerProvider).pickOne();
    if (!ref.mounted) return false;
    if (pick.rejected.isNotEmpty) {
      state = AlbumCoverState.failed(rejectedPhotosNotice(pick.rejected));
      return false;
    }
    final photo = pick.photos.firstOrNull;
    if (photo == null) return false;
    return _change(
      () => ref.read(photosRepositoryProvider).uploadCover(_albumId, photo),
      coverUpdatedNotice,
      AlbumNoticePlace.album,
    );
  }

  /// Quita la portada, sin confirmar: se puede volver a poner (HU-20).
  Future<bool> remove() => _change(
    () => ref.read(photosRepositoryProvider).removeCover(_albumId),
    coverRemovedNotice,
    AlbumNoticePlace.album,
  );

  Future<bool> _change(
    Future<void> Function() request,
    String notice,
    AlbumNoticePlace place,
  ) async {
    if (state.isSending) return false;
    state = const AlbumCoverState.sending();
    // Se leen antes del await: después el ViewModel pudo cerrarse.
    final notices = ref.read(albumNoticeProvider.notifier);
    final oldCover = ref.read(photosRepositoryProvider).cover(_albumId);
    final error = await callApi(request, 'al cambiar la portada');
    if (error != null) {
      if (ref.mounted) _fail(error);
      return false;
    }
    notices.show(notice, place);
    // La portada subida siempre tiene la misma ruta: sin esto se vería la
    // anterior que quedó en el imageCache.
    await oldCover.evict();
    if (!ref.mounted) return true;
    _refreshAlbum();
    state = const AlbumCoverState();
    return true;
  }

  void _fail(ApiError error) {
    // 404: el álbum ya no está o la foto ya no está en él. Al recargar, el
    // álbum dice "no disponible" o la cuadrícula deja de mostrarla.
    if (error.code == ApiErrorCode.notFound) {
      _refreshAlbum();
      ref.read(albumPhotosProvider(_albumId).notifier).reload();
    }
    state = AlbumCoverState.failed(_message(error));
  }

  void _refreshAlbum() => ref
    ..invalidate(albumProvider(_albumId))
    ..invalidate(myAlbumsProvider);

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.albumPermissionDenied => coverDeniedMessage,
    ApiErrorCode.notFound => photoGoneNotice,
    ApiErrorCode.photoTooLarge => UploadProblem.tooLarge.message,
    ApiErrorCode.unsupportedPhotoType => UploadProblem.unsupportedType.message,
    _ => AuthMessages.general(error),
  };
}

final albumCoverProvider = NotifierProvider.autoDispose
    .family<AlbumCoverViewModel, AlbumCoverState, String>(
      AlbumCoverViewModel.new,
    );
