import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photos_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'album_photos_view_model.dart';
import 'upload_photos_state.dart' show UploadProblem;

/// La hoja "Editar foto" (HU-24, design.md §14.3): la fecha y el lugar de
/// una foto ya subida.
@immutable
class EditPhotoState {
  const EditPhotoState({
    required this.original,
    required this.date,
    required this.location,
    this.isSaving = false,
    this.errorMessage,
  });

  final Photo original;
  final PhotoDate date;
  final PhotoLocation? location;
  final bool isSaving;
  final String? errorMessage;

  /// Solo lo que cambió; vacío si nada cambió.
  PhotoChanges get changes => PhotoChanges(
    date: date == original.takenOn ? null : date,
    location: location,
    locationChanged: location != original.location,
  );

  bool get hasChanges => !changes.isEmpty;

  EditPhotoState copyWith({
    PhotoDate? date,
    PhotoLocation? Function()? location,
    bool? isSaving,
    String? errorMessage,
  }) => EditPhotoState(
    original: original,
    date: date ?? this.date,
    location: location == null ? this.location : location(),
    isSaving: isSaving ?? this.isSaving,
    errorMessage: errorMessage,
  );
}

const editPhotoDeniedMessage = 'Solo puedes cambiar las fotos que subiste.';
const editInvalidLocationMessage = 'Elige otro lugar.';

typedef EditPhotoArgs = ({String albumId, Photo photo});

class EditPhotoViewModel extends Notifier<EditPhotoState> with SetIfMounted {
  EditPhotoViewModel(this._args);

  final EditPhotoArgs _args;

  @override
  EditPhotoState build() => EditPhotoState(
    original: _args.photo,
    date: _args.photo.takenOn,
    location: _args.photo.location,
  );

  void setDate(PhotoDate date) {
    if (!state.isSaving) state = state.copyWith(date: date);
  }

  /// Pone o quita (null) el lugar.
  void setLocation(PhotoLocation? location) {
    if (!state.isSaving) state = state.copyWith(location: () => location);
  }

  /// Guarda lo que cambió. True si la hoja se cierra: guardada, o la foto ya
  /// no está (se avisa y se recarga la lista).
  Future<bool> save() async {
    final changes = state.changes;
    if (state.isSaving || changes.isEmpty) return false;
    state = state.copyWith(isSaving: true);
    final photos = ref.read(albumPhotosProvider(_args.albumId).notifier);
    final notice = ref.read(albumNoticeProvider.notifier);
    Photo? saved;
    final error = await callApi(() async {
      saved = await ref
          .read(photosRepositoryProvider)
          .update(_args.albumId, _args.photo.id, changes);
    }, 'al editar una foto');
    if (saved case final photo?) {
      photos.replace(photo);
      notice.show(photoUpdatedNotice, AlbumNoticePlace.photo);
      return true;
    }
    if (error?.code == ApiErrorCode.notFound) {
      notice.show(photoGoneNotice, AlbumNoticePlace.photo);
      photos.reload();
      return true;
    }
    setIfMounted(
      state.copyWith(isSaving: false, errorMessage: _message(error)),
    );
    return false;
  }

  static String _message(ApiError? error) => switch (error?.code) {
    ApiErrorCode.albumPermissionDenied => editPhotoDeniedMessage,
    ApiErrorCode.invalidPhotoDate => UploadProblem.invalidDate.message,
    ApiErrorCode.invalidLocation => editInvalidLocationMessage,
    _ => AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown)),
  };
}

final editPhotoProvider = NotifierProvider.autoDispose
    .family<EditPhotoViewModel, EditPhotoState, EditPhotoArgs>(
      EditPhotoViewModel.new,
    );
