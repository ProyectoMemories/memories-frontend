import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/api_error.dart';
import '../../repositories/invitations_repository.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_validators.dart';
import '../form_status.dart';
import 'album_invitations_view_model.dart';
import 'album_notice.dart';

enum InviteField { email }

class InviteState extends FormStatus<InviteField> {
  const InviteState({
    this.role = AlbumRole.editor,
    super.isSending,
    super.errors,
    super.errorMessage,
  });

  final AlbumRole role;

  InviteState copyWith({
    AlbumRole? role,
    bool isSending = false,
    Map<InviteField, String> errors = const {},
    String? errorMessage,
  }) => InviteState(
    role: role ?? this.role,
    isSending: isSending,
    errors: errors,
    errorMessage: errorMessage,
  );
}

const alreadyMemberMessage = 'Esta persona ya es miembro del álbum.';
const cannotInviteYourselfMessage = 'Ese es tu correo: ya eres el dueño.';
const albumFullMessage = 'Un álbum puede tener hasta 10 personas.';
const albumGoneMessage = 'Este álbum ya no está disponible.';

/// "Invitar al álbum" (HU-10, design.md §10.2).
class InviteViewModel extends Notifier<InviteState> {
  InviteViewModel(this._albumId);

  final String _albumId;

  @override
  InviteState build() => const InviteState();

  void setRole(AlbumRole role) {
    if (!state.isSending) state = state.copyWith(role: role);
  }

  /// Devuelve true si se envió: la pantalla vuelve a "Miembros".
  Future<bool> send(String text) async {
    if (state.isSending) return false;
    final email = text.trim();
    final invalid = AuthValidators.email(email);
    if (invalid != null) {
      state = state.copyWith(
        errors: {
          InviteField.email: email.isEmpty
              ? 'Escribe el correo de la persona.'
              : invalid,
        },
      );
      return false;
    }
    state = state.copyWith(isSending: true);
    final repository = ref.read(invitationsRepositoryProvider);
    final invitations = ref.read(albumInvitationsProvider(_albumId).notifier);
    final notice = ref.read(albumNoticeProvider.notifier);
    late Invitation sent;
    final error = await callApi(
      () async => sent = await repository.invite(_albumId, email, state.role),
      'al invitar',
    );
    if (error == null) {
      invitations.addSent(sent);
      notice.show(invitationSentNotice, AlbumNoticePlace.members);
    }
    // Leer `state` con el ViewModel ya desechado lanza: si la persona salió
    // a mitad del envío, no hay nada que mostrar.
    if (!ref.mounted) return error == null;
    state = error == null ? state.copyWith() : _failed(error);
    return error == null;
  }

  InviteState _failed(ApiError error) {
    final field = switch (error.code) {
      ApiErrorCode.alreadyMember => alreadyMemberMessage,
      ApiErrorCode.cannotInviteYourself => cannotInviteYourselfMessage,
      ApiErrorCode.albumFull => albumFullMessage,
      ApiErrorCode.validationError => 'Escribe un correo válido.',
      _ => null,
    };
    if (field != null) {
      return state.copyWith(errors: {InviteField.email: field});
    }
    final gone =
        error.code == ApiErrorCode.notFound ||
        error.code == ApiErrorCode.albumPermissionDenied;
    return state.copyWith(
      errorMessage: gone ? albumGoneMessage : AuthMessages.general(error),
    );
  }
}

final inviteViewModelProvider = NotifierProvider.autoDispose
    .family<InviteViewModel, InviteState, String>(InviteViewModel.new);
