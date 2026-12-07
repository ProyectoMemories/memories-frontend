import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../auth/login_notice.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

enum CloseAccountField { currentPassword }

/// Estado de las hojas que cierran la cuenta con la contraseña actual:
/// desactivar (HU-03, D87) y eliminar (HU-04, D88).
typedef CloseAccountState = FormStatus<CloseAccountField>;

/// Lo común de desactivar y eliminar: validar la contraseña, llamar a la API
/// y, si sale bien, dejar el aviso para Iniciar sesión. La app queda sin
/// sesión y el router lleva al login.
abstract class CloseAccountViewModel extends Notifier<CloseAccountState>
    with SetIfMounted {
  /// Aviso que muestra Iniciar sesión al terminar.
  String get notice;

  /// Para el registro de un error inesperado ("al desactivar la cuenta").
  String get failureContext;

  /// La llamada a la sesión que corresponde.
  Future<void> send(SessionNotifier session, String currentPassword);

  @override
  CloseAccountState build() => const CloseAccountState();

  Future<bool> submit(String currentPassword) async {
    if (state.isSending) return false;
    if (currentPassword.isEmpty) {
      state = const CloseAccountState(
        errors: {
          CloseAccountField.currentPassword: 'Escribe tu contraseña actual.',
        },
      );
      return false;
    }
    state = const CloseAccountState.sending();
    // Se leen antes del await: después el notifier podría ya no existir.
    final loginNotice = ref.read(loginNoticeProvider.notifier);
    final session = ref.read(sessionProvider.notifier);
    final error = await callApi(
      () => send(session, currentPassword),
      failureContext,
    );
    if (error != null) {
      setIfMounted(_stateFor(error));
      return false;
    }
    // La sesión ya pasó a "sin sesión"; el router lleva al login en el
    // próximo cuadro, así que el aviso llega antes de que lo lea.
    loginNotice.show(notice);
    return true;
  }

  static CloseAccountState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.currentPasswordIncorrect) {
      return const CloseAccountState(
        errors: {
          CloseAccountField.currentPassword:
              'La contraseña actual no es correcta.',
        },
      );
    }
    return CloseAccountState.failed(AuthMessages.general(error));
  }
}
