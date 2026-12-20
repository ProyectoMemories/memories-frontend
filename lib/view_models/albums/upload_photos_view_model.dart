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
    final pick = await ref.read(photoPickerProvider).pickMany(limit: room);
    if (!ref.mounted || pick.isEmpty) return;
    final picked = pick.photos;
    final tooMany = pick.tooMany || picked.length > room;
    if (picked.isEmpty) {
      // Nada se agregó: no se toca "Usar esta fecha".
      state = state.copyWith(rejected: pick.rejected, tooManyPicked: tooMany);
      return;
    }
    final added = [for (final photo in picked.take(room)) _newItem(photo)];
    // P5: si alguna trajo su fecha, "Usar esta fecha" se desmarca para no
    // pisarla; si ninguna, se queda como estaba.
    final anyFromPhoto = added.any((item) => item.fromPhoto);
    setIfMounted(
      state.copyWith(
        items: [...state.items, ...added],
        sameDate: (state.items.isEmpty || state.sameDate) && !anyFromPhoto,
        tooManyPicked: tooMany,
        rejected: pick.rejected,
      ),
    );
  }

  /// Con la fecha de la foto si es válida (HU-25); si no, la de la que se ve
  /// con "Usar esta fecha", o la inicial. El lugar es el de la que se ve.
  UploadItem _newItem(PickedPhoto photo) {
    final location = state.selectedItem?.location;
    final taken = photo.takenOn;
    if (taken != null && _isValid(taken)) {
      return UploadItem(photo, taken, location: location, fromPhoto: true);
    }
    final shown = state.sameDate ? state.selectedItem?.date : null;
    return UploadItem(photo, shown ?? _initialDate(), location: location);
  }

  /// Una fecha leída fuera de 1900 al día de hoy no se usa (RN-85).
  bool _isValid(PhotoDate date) =>
      date.year >= _firstYear && !date.isFuture(ref.read(todayProvider)());

  static const _firstYear = 1900;

  void select(int index) {
    if (index < state.items.length) {
      state = state.copyWith(
        selected: index,
        tooManyPicked: false,
        rejected: const [],
      );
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
      rejected: const [],
    );
  }

  /// Cambia la fecha de la foto elegida, o de todas con "Usar esta fecha".
  void setDate(PhotoDate date) =>
      _change(state.sameDate, (item) => item.withDate(date));

  /// Pone o quita (null) el lugar de la foto elegida, o de todas con "Usar
  /// este lugar" (HU-21).
  void setLocation(PhotoLocation? location) =>
      _change(state.samePlace, (item) => item.withLocation(location));

  /// Al marcar "Usar esta fecha", las demás toman la de la que se ve.
  void setSameDate(bool sameDate) {
    if (state.isUploading) return;
    state = state.copyWith(sameDate: sameDate);
    final selected = state.selectedItem;
    if (sameDate && selected != null) {
      _changeOthers((item) => item.withDate(selected.date));
    }
  }

  /// Al marcar "Usar este lugar", las demás toman el de la que se ve.
  void setSamePlace(bool samePlace) {
    if (state.isUploading) return;
    state = state.copyWith(samePlace: samePlace);
    final selected = state.selectedItem;
    if (samePlace && selected != null) {
      _changeOthers((item) => item.withLocation(selected.location));
    }
  }

  void _change(bool all, UploadItem Function(UploadItem item) change) {
    if (state.isUploading) return;
    state = state.copyWith(
      items: [
        for (final (index, item) in state.items.indexed)
          all || index == state.selected ? change(item) : item,
      ],
    );
  }

  /// La que se ve queda igual: así no pierde "Desde la foto".
  void _changeOthers(UploadItem Function(UploadItem item) change) {
    state = state.copyWith(
      items: [
        for (final (index, item) in state.items.indexed)
          index == state.selected ? item : change(item),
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
