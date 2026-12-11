import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/invitations_repository.dart';
import '../auth/auth_messages.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';
import 'album_notice.dart';
import 'my_albums_view_model.dart';

/// Lo que muestra "Aceptar invitación" (HU-12, design.md §10.2).
sealed class InvitationState {
  const InvitationState();
}

/// Sin sesión: no se llama a la API y se pide entrar.
class InvitationSignedOut extends InvitationState {
  const InvitationSignedOut();
}

class InvitationReady extends InvitationState {
  const InvitationReady(
    this.preview, {
    this.isAccepting = false,
    this.errorMessage,
  });

  final InvitationPreview preview;
  final bool isAccepting;

  /// Error al aceptar que no cambia la invitación (sin conexión…).
  final String? errorMessage;
}

class InvitationAccepted extends InvitationState {
  const InvitationAccepted(this.joined);

  final JoinedAlbum joined;
}

enum InvitationProblemKind { expired, notFound, otherAccount }

/// El enlace no sirve para esta cuenta: cada caso tiene su mensaje.
class InvitationProblem extends InvitationState {
  const InvitationProblem(this.kind);

  final InvitationProblemKind kind;
}

/// Abre `/invitations?token=` (HU-12). Un fallo de conexión al cargar queda
/// como `AsyncError` y se reintenta con [retry].
class InvitationViewModel extends AsyncNotifier<InvitationState> {
  InvitationViewModel(this._token);

  final String? _token;

  @override
  Future<InvitationState> build() async {
    final session = ref.watch(sessionProvider);
    if (session != SessionStatus.signedIn) return const InvitationSignedOut();
    final token = _token;
    if (token == null || token.isEmpty) {
      return const InvitationProblem(InvitationProblemKind.notFound);
    }
    try {
      return InvitationReady(
        await ref.read(invitationsRepositoryProvider).preview(token),
      );
    } on ApiError catch (error) {
      return _problemFor(error) ?? (throw error);
    }
  }

  void retry() => ref.invalidateSelf();

  Future<void> accept() async {
    final current = state.value;
    final token = _token;
    if (current is! InvitationReady || current.isAccepting || token == null) {
      return;
    }
    state = AsyncData(InvitationReady(current.preview, isAccepting: true));
    final repository = ref.read(invitationsRepositoryProvider);
    final notice = ref.read(albumNoticeProvider.notifier);
    late JoinedAlbum joined;
    final error = await callApi(
      () async => joined = await repository.accept(token),
      'al aceptar una invitación',
    );
    if (!ref.mounted) return;
    if (error != null) {
      state = AsyncData(
        _problemFor(error) ??
            InvitationReady(
              current.preview,
              errorMessage: AuthMessages.general(error),
            ),
      );
      return;
    }
    ref.invalidate(myAlbumsProvider);
    notice.show(
      joinedAlbumNotice(current.preview.albumName),
      AlbumNoticePlace.album,
    );
    state = AsyncData(InvitationAccepted(joined));
  }

  static InvitationProblem? _problemFor(ApiError error) => switch (error.code) {
    ApiErrorCode.invitationExpired => const InvitationProblem(
      InvitationProblemKind.expired,
    ),
    ApiErrorCode.invitationNotFound => const InvitationProblem(
      InvitationProblemKind.notFound,
    ),
    ApiErrorCode.invitationForAnotherAccount => const InvitationProblem(
      InvitationProblemKind.otherAccount,
    ),
    _ => null,
  };

  /// Mensaje para el `AsyncError` del estado.
  static String messageFor(Object error) =>
      error is ApiError ? AuthMessages.general(error) : AuthMessages.unexpected;
}

final invitationViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<InvitationViewModel, InvitationState, String?>(
      InvitationViewModel.new,
      retry: (_, _) => null,
    );

/// true si la persona fue a crear su cuenta desde una invitación: "Revisa tu
/// correo" le recuerda volver a abrir el enlace (P2 de A3). Vive en memoria:
/// el enlace sigue en su correo. Se borra al cambiar la sesión (al entrar).
class InvitationSignup extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(sessionProvider);
    return false;
  }

  void start() => state = true;
}

final invitationSignupProvider = NotifierProvider<InvitationSignup, bool>(
  InvitationSignup.new,
);
