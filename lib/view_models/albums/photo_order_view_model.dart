import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_view_model.dart';

/// La hoja "Ordenar fotos" no tiene campos: solo las opciones y su mensaje.
enum PhotoOrderField { none }

typedef PhotoOrderState = FormStatus<PhotoOrderField>;

const photoOrderDeniedMessage = 'Solo el dueño puede cambiar el orden.';
const photoOrderChangedNotice = 'Orden de las fotos cambiado.';

/// Cambia el modo de orden del álbum (HU-29, RN-87, design.md §16.2). Solo
/// el dueño ve las opciones; decide la API.
class PhotoOrderViewModel extends Notifier<PhotoOrderState> with SetIfMounted {
  PhotoOrderViewModel(this._albumId);

  final String _albumId;

  @override
  PhotoOrderState build() => const PhotoOrderState();

  /// true si quedó en [order] (también si ya lo estaba, sin llamar a la API).
  /// Al recargar el álbum, la cuadrícula vuelve a pedir las fotos en el modo
  /// nuevo (`AlbumPhotosViewModel`).
  Future<bool> choose(PhotoOrder order, {required PhotoOrder current}) async {
    if (state.isSending) return false;
    if (order == current) return true;
    state = const PhotoOrderState.sending();
    final notices = ref.read(albumNoticeProvider.notifier);
    final error = await callApi(
      () => ref
          .read(albumsRepositoryProvider)
          .update(_albumId, AlbumChanges(photoOrder: order)),
      'al cambiar el orden de las fotos',
    );
    if (!ref.mounted) return error == null;
    // Con o sin error se recarga: un 403 o un 404 dicen que el álbum cambió.
    ref.invalidate(albumProvider(_albumId));
    if (error != null) {
      state = PhotoOrderState.failed(_message(error));
      return false;
    }
    notices.show(photoOrderChangedNotice, AlbumNoticePlace.album);
    state = const PhotoOrderState();
    return true;
  }

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.albumPermissionDenied => photoOrderDeniedMessage,
    ApiErrorCode.notFound => 'Este álbum ya no está disponible.',
    _ => AuthMessages.general(error),
  };
}

final photoOrderProvider = NotifierProvider.autoDispose
    .family<PhotoOrderViewModel, PhotoOrderState, String>(
      PhotoOrderViewModel.new,
    );
