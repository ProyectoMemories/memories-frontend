import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/memories_repository.dart';
import '../albums/album_notice.dart';
import '../albums/album_view_model.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_memories_view_model.dart';
import 'memory_view_model.dart';

/// La hoja no tiene campos: solo el botón y su mensaje.
enum DeleteMemoryField { none }

typedef DeleteMemoryState = FormStatus<DeleteMemoryField>;

const memoryDeletedNotice = 'Recuerdo eliminado.';
const deleteMemoryDeniedMessage = 'Ya no puedes eliminar este recuerdo.';

/// "¿Eliminar "`<título>`"?" (HU-07, RF-08, RN-33, RN-58).
class DeleteMemoryViewModel extends Notifier<DeleteMemoryState>
    with SetIfMounted {
  DeleteMemoryViewModel(this._args);

  final MemoryArgs _args;

  @override
  DeleteMemoryState build() => const DeleteMemoryState();

  /// Lo elimina; true si ya no está (también si otro lo borró antes: 404).
  Future<bool> delete() async {
    if (state.isSending) return false;
    state = const DeleteMemoryState.sending();
    final repository = ref.read(memoriesRepositoryProvider);
    final error = await callApi(
      () => repository.delete(_args.albumId, _args.memoryId),
      'al eliminar un recuerdo',
    );
    if (error != null && error.code != ApiErrorCode.notFound) {
      if (error.code == ApiErrorCode.albumPermissionDenied && ref.mounted) {
        // Perdí el permiso mientras tanto: el visor y el álbum se recargan
        // y "Eliminar" desaparece.
        ref
          ..invalidate(memoryProvider(_args))
          ..invalidate(albumProvider(_args.albumId));
      }
      setIfMounted(DeleteMemoryState.failed(_message(error)));
      return false;
    }
    ref
        .read(albumNoticeProvider.notifier)
        .show(memoryDeletedNotice, AlbumNoticePlace.memories);
    if (!ref.mounted) return true;
    ref
        .read(albumMemoriesProvider(_args.albumId).notifier)
        .removed(_args.memoryId);
    // Recarga el álbum (design §5): uno que falló no estaba en
    // "RECUERDOS · N", así que restar 1 lo dejaría mal.
    ref.invalidate(albumProvider(_args.albumId));
    setIfMounted(const DeleteMemoryState());
    return true;
  }

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.albumPermissionDenied => deleteMemoryDeniedMessage,
    _ => AuthMessages.general(error),
  };
}

final deleteMemoryProvider = NotifierProvider.autoDispose
    .family<DeleteMemoryViewModel, DeleteMemoryState, MemoryArgs>(
      DeleteMemoryViewModel.new,
    );
