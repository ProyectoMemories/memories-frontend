import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photo_saver.dart';
import '../../repositories/photos_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import '../report_unexpected.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'photo_download_name.dart';

const photoSavedNotice = 'Foto guardada en tu teléfono.';
const photoDownloadedNotice = 'Foto descargada.';
const downloadNetworkMessage =
    'No se pudo descargar la foto. Revisa tu conexión e inténtalo de nuevo.';
const saveDeniedMessage =
    'Para guardar fotos, Memories necesita permiso. Puedes darlo en Ajustes.';
const saveNoSpaceMessage =
    'No hay espacio en el teléfono para guardar la foto.';

typedef DownloadPhotoArgs = ({String albumId, String photoId});

/// "Descargar" en "Foto" (HU-33, D105, design.md §17.4). El estado es true
/// mientras baja: el botón no se puede tocar otra vez.
class DownloadPhotoViewModel extends Notifier<bool> with SetIfMounted {
  DownloadPhotoViewModel(this._args);

  final DownloadPhotoArgs _args;

  @override
  bool build() => false;

  /// Baja la foto y la guarda. Devuelve el mensaje de error para el aviso de
  /// la vista, o null si salió bien (el aviso lo pone [AlbumNotice]) o si la
  /// foto ya no está (se avisa y se recarga la lista, como al editarla).
  Future<String?> download(Photo photo) async {
    if (state) return null;
    state = true;
    // Se leen antes del await: la vista puede cerrarse mientras baja.
    final repository = ref.read(photosRepositoryProvider);
    final saver = ref.read(photoSaverProvider);
    final photos = ref.read(albumPhotosProvider(_args.albumId).notifier);
    final notice = ref.read(albumNoticeProvider.notifier);
    ApiFile? file;
    final error = await callApi(() async {
      file = await repository.download(_args.albumId, _args.photoId);
    }, 'al descargar una foto');
    String? message;
    if (file case final file?) {
      message = await _save(saver, file, photo);
      if (message == null) {
        notice.show(
          saver.savesToGallery ? photoSavedNotice : photoDownloadedNotice,
          AlbumNoticePlace.photo,
        );
      }
    } else if (error?.code == ApiErrorCode.notFound) {
      notice.show(photoGoneNotice, AlbumNoticePlace.photo);
      photos.reload();
    } else {
      message = error?.code == ApiErrorCode.network
          ? downloadNetworkMessage
          : AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown));
    }
    setIfMounted(false);
    return message;
  }

  static Future<String?> _save(
    PhotoSaver saver,
    ApiFile file,
    Photo photo,
  ) async {
    try {
      final name = photoDownloadName(photo, file.contentType);
      await saver.save(file.bytes, name, file.contentType);
      return null;
    } on PhotoSaveError catch (error) {
      return switch (error.problem) {
        PhotoSaveProblem.denied => saveDeniedMessage,
        PhotoSaveProblem.noSpace => saveNoSpaceMessage,
      };
    } catch (error, stackTrace) {
      reportUnexpected(error, stackTrace, 'al guardar una foto descargada');
      return AuthMessages.unexpected;
    }
  }
}

final downloadPhotoProvider = NotifierProvider.autoDispose
    .family<DownloadPhotoViewModel, bool, DownloadPhotoArgs>(
      DownloadPhotoViewModel.new,
    );
