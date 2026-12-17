import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photo_picker.dart';
import '../../repositories/photos_repository.dart';
import '../auth/register_view_model.dart' show todayProvider;
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'album_view_model.dart';
import 'upload_photos_state.dart';

export 'upload_photos_state.dart';

/// "Subir fotos" (HU-17, HU-21, design.md §12.3 y §14.3): elegir, poner la
/// fecha y el lugar, y subir de a una (RN-39).
class UploadPhotosViewModel extends Notifier<UploadPhotosState>
    with SetIfMounted {
  UploadPhotosViewModel(this._albumId);

  final String _albumId;

  @override
  UploadPhotosState build() => const UploadPhotosState();

  /// Abre la galería y suma lo elegido, hasta 20 en total.
  Future<void> pick() async {
    if (state.isUploading) return;
    final room = PhotoPicker.maxPerBatch - state.items.length;
    if (room <= 0) {
      state = state.copyWith(tooManyPicked: true);
      return;
    }
    final picked = await ref.read(photoPickerProvider).pickMany(limit: room);
    if (!ref.mounted || picked.isEmpty) return;
    // En web el selector no respeta el límite: se quedan las primeras.
    final date = state.selectedItem?.date ?? _initialDate();
    // Las que se suman toman el lugar de la que se ve, como la fecha.
    final location = state.selectedItem?.location;
    setIfMounted(
      state.copyWith(
        items: [
          ...state.items,
          for (final photo in picked.take(room))
            UploadItem(photo, date, location: location),
        ],
        tooManyPicked: picked.length > room,
      ),
    );
  }

  void select(int index) {
    if (index < state.items.length) {
      state = state.copyWith(selected: index, tooManyPicked: false);
    }
  }

  /// Quita una foto de la tira antes de subir.
  void remove(int index) {
    if (state.isUploading || index >= state.items.length) return;
    final items = [...state.items]..removeAt(index);
    state = state.copyWith(
      items: items,
      selected: state.selected.clamp(0, items.isEmpty ? 0 : items.length - 1),
      tooManyPicked: false,
    );
  }

  /// Cambia la fecha de la foto elegida, o de todas con la casilla.
  void setDate(PhotoDate date) => _change((item) => item.withDate(date));

  /// Pone o quita (null) el lugar de la foto elegida, o de todas con la
  /// casilla (HU-21).
  void setLocation(PhotoLocation? location) =>
      _change((item) => item.withLocation(location));

  /// Al marcar "Usar esta fecha y lugar", todas toman los de la elegida.
  void setSameDetails(bool sameDetails) {
    if (state.isUploading) return;
    state = state.copyWith(sameDetails: sameDetails);
    final selected = state.selectedItem;
    if (!sameDetails || selected == null) return;
    _change(
      (item) => item.withDate(selected.date).withLocation(selected.location),
    );
  }

  void _change(UploadItem Function(UploadItem item) change) {
    if (state.isUploading) return;
    state = state.copyWith(
      items: [
        for (final (index, item) in state.items.indexed)
          state.sameDetails || index == state.selected ? change(item) : item,
      ],
    );
  }

  /// Sube de a una. Las que suben pasan a la cuadrícula al momento; si la
  /// persona sale a la mitad, esas se quedan (HU-17).
  Future<UploadResult> upload() async {
    final items = state.items;
    if (state.isUploading || items.isEmpty) {
      return (outcome: UploadOutcome.ignored, notice: null);
    }
    final repository = ref.read(photosRepositoryProvider);
    final photos = ref.read(albumPhotosProvider(_albumId).notifier);
    final failed = <UploadItem>[];
    for (final (index, item) in items.indexed) {
      setIfMounted(
        state.copyWith(uploading: (current: index + 1, total: items.length)),
      );
      Photo? uploaded;
      final error = await callApi(() async {
        uploaded = await repository.upload(
          _albumId,
          item.photo,
          item.date,
          location: item.location,
        );
      }, 'al subir una foto');
      // Aunque haya salido de la pantalla, la que terminó ya está en el
      // álbum: va a la cuadrícula (su ViewModel se leyó antes del await).
      if (uploaded case final photo?) photos.add([photo]);
      // Salió de la pantalla: las que faltan no se suben.
      if (!ref.mounted) return (outcome: UploadOutcome.stopped, notice: null);
      if (error == null) continue;
      if (_stops(error)) return _stop(error);
      failed.add(item.withProblem(_problem(error)));
    }
    return _finish(failed, items.length);
  }

  UploadResult _finish(List<UploadItem> failed, int total) {
    if (failed.isEmpty) {
      ref
          .read(albumNoticeProvider.notifier)
          .show(uploadedNotice(total), AlbumNoticePlace.album);
      state = const UploadPhotosState();
      return (outcome: UploadOutcome.allUploaded, notice: null);
    }
    state = state.copyWith(items: failed, selected: 0, clearUploading: true);
    return (
      outcome: UploadOutcome.someFailed,
      notice: partialUploadNotice(total - failed.length, total),
    );
  }

  static bool _stops(ApiError error) =>
      error.code == ApiErrorCode.albumPermissionDenied ||
      error.code == ApiErrorCode.notFound;

  // 404: el álbum, al recargarse, se ve "no disponible". 403: me pasaron a
  // lector; al recargarse ya no veo "Subir fotos".
  UploadResult _stop(ApiError error) {
    if (error.code == ApiErrorCode.albumPermissionDenied) {
      ref
          .read(albumNoticeProvider.notifier)
          .show(uploadDeniedNotice, AlbumNoticePlace.album);
    }
    ref.read(albumProvider(_albumId).notifier).reload();
    state = state.copyWith(clearUploading: true);
    return (outcome: UploadOutcome.stopped, notice: null);
  }

  static UploadProblem _problem(ApiError error) => switch (error.code) {
    ApiErrorCode.photoTooLarge => UploadProblem.tooLarge,
    ApiErrorCode.unsupportedPhotoType => UploadProblem.unsupportedType,
    ApiErrorCode.invalidPhotoDate => UploadProblem.invalidDate,
    ApiErrorCode.invalidLocation => UploadProblem.invalidLocation,
    _ => UploadProblem.failed,
  };

  /// P3: el mes de inicio del álbum, o el mes actual si no tiene fecha o
  /// si su fecha todavía no llega.
  PhotoDate _initialDate() {
    final now = ref.read(todayProvider)();
    final start = ref.read(albumProvider(_albumId)).value?.dates?.start;
    final fromAlbum = start == null ? null : PhotoDate(start.year, start.month);
    if (fromAlbum != null && !fromAlbum.isFuture(now)) return fromAlbum;
    return PhotoDate(now.year, now.month);
  }
}

final uploadPhotosProvider = NotifierProvider.autoDispose
    .family<UploadPhotosViewModel, UploadPhotosState, String>(
      UploadPhotosViewModel.new,
    );
