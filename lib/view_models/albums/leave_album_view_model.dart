import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';
import '../../repositories/members_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'my_albums_view_model.dart';

/// La hoja no tiene campos: solo el botón y su mensaje.
enum LeaveAlbumField { none }

typedef LeaveAlbumState = FormStatus<LeaveAlbumField>;

/// "¿Salir de …?" (HU-16, RN-70, design.md §11.2).
class LeaveAlbumViewModel extends Notifier<LeaveAlbumState> with SetIfMounted {
  @override
  LeaveAlbumState build() => const LeaveAlbumState();

  /// Sale del álbum; true si ya no soy miembro (también si ya no lo era).
  Future<bool> leave(Album album) async {
    if (state.isSending) return false;
    state = const LeaveAlbumState.sending();
    final repository = ref.read(membersRepositoryProvider);
    final notice = ref.read(albumNoticeProvider.notifier);
    final error = await callApi(
      () => repository.leave(album.id),
      'al salir del álbum',
    );
    // 404: ya no era miembro (me sacaron o salí desde otro equipo).
    if (error != null && error.code != ApiErrorCode.notFound) {
      setIfMounted(LeaveAlbumState.failed(AuthMessages.general(error)));
      return false;
    }
    notice.show(leftAlbumNotice(album.name), AlbumNoticePlace.home);
    if (!ref.mounted) return true;
    ref.invalidate(myAlbumsProvider);
    setIfMounted(const LeaveAlbumState());
    return true;
  }
}

final leaveAlbumViewModelProvider =
    NotifierProvider.autoDispose<LeaveAlbumViewModel, LeaveAlbumState>(
      LeaveAlbumViewModel.new,
    );
