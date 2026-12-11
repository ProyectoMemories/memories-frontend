import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/invitations_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';

/// Las invitaciones pendientes de un álbum, en "Miembros" (HU-11, design.md
/// §10.2).
///
/// `null` es "no disponible": el álbum no existe o ya no es mío (404 o 403,
/// D60, D93). Un fallo de conexión queda como `AsyncError`.
class AlbumInvitationsViewModel extends AsyncNotifier<List<Invitation>?> {
  AlbumInvitationsViewModel(this._albumId);

  final String _albumId;

  @override
  Future<List<Invitation>?> build() async {
    try {
      return await ref.read(invitationsRepositoryProvider).pending(_albumId);
    } on ApiError catch (error) {
      if (_isGone(error)) return null;
      rethrow;
    }
  }

  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Pone la invitación nueva arriba. Si ese correo ya tenía una, la API la
  /// anuló (RN-77): se reemplaza su fila.
  void addSent(Invitation invitation) {
    if (!ref.mounted) return;
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      invitation,
      for (final item in list)
        if (item.email != invitation.email) item,
    ]);
  }

  /// Anula una pendiente. Devuelve el mensaje de error, o null si salió bien
  /// (entonces deja el aviso "Invitación anulada").
  Future<String?> revoke(String invitationId) async {
    final repository = ref.read(invitationsRepositoryProvider);
    final notice = ref.read(albumNoticeProvider.notifier);
    final error = await callApi(
      () => repository.revoke(_albumId, invitationId),
      'al anular una invitación',
    );
    if (!ref.mounted) return null;
    if (error != null) {
      if (!_isGone(error)) return AuthMessages.general(error);
      state = const AsyncData(null);
      return null;
    }
    final list = state.value ?? const [];
    state = AsyncData([
      for (final item in list)
        if (item.id != invitationId) item,
    ]);
    notice.show(invitationRevokedNotice, AlbumNoticePlace.members);
    return null;
  }

  static bool _isGone(ApiError error) =>
      error.code == ApiErrorCode.notFound ||
      error.code == ApiErrorCode.albumPermissionDenied;
}

final albumInvitationsProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumInvitationsViewModel, List<Invitation>?, String>(
      AlbumInvitationsViewModel.new,
      retry: (_, _) => null,
    );
