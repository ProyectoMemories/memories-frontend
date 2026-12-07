import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../auth/login_notice.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

enum DeactivateAccountField { currentPassword }

/// Estado de la hoja "¿Desactivar tu cuenta?" (HU-03, D87).
typedef DeactivateAccountState = FormStatus<DeactivateAccountField>;

/// Aviso de Iniciar sesión después de desactivar (RN-68).
const accountDeactivatedNotice =
    'Tu cuenta está desactivada. Para volver, inicia sesión.';

class DeactivateAccountViewModel extends Notifier<DeactivateAccountState>
    with SetIfMounted {
  @override
  DeactivateAccountState build() => const DeactivateAccountState();

  /// Desactiva la cuenta. Si sale bien, la app queda sin sesión y el router
  /// lleva a Iniciar sesión, que muestra [accountDeactivatedNotice].
  Future<bool> deactivate(String currentPassword) async {
    if (state.isSending) return false;
    if (currentPassword.isEmpty) {
      state = const DeactivateAccountState(
        errors: {
          DeactivateAccountField.currentPassword:
              'Escribe tu contraseña actual.',
        },
      );
      return false;
    }
    state = const DeactivateAccountState.sending();
    // Se leen antes del await: después el notifier podría ya no existir.
    final notice = ref.read(loginNoticeProvider.notifier);
    final session = ref.read(sessionProvider.notifier);
    final error = await callApi(
      () => session.deactivateAccount(currentPassword),
      'al desactivar la cuenta',
    );
    if (error != null) {
      setIfMounted(_stateFor(error));
      return false;
    }
    // La sesión ya pasó a "sin sesión"; el router lleva al login en el
    // próximo cuadro, así que el aviso llega antes de que lo lea.
    notice.show(accountDeactivatedNotice);
    return true;
  }

  static DeactivateAccountState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.currentPasswordIncorrect) {
      return const DeactivateAccountState(
        errors: {
          DeactivateAccountField.currentPassword:
              'La contraseña actual no es correcta.',
        },
      );
    }
    return DeactivateAccountState.failed(AuthMessages.general(error));
  }
}

final deactivateAccountViewModelProvider =
    NotifierProvider.autoDispose<
      DeactivateAccountViewModel,
      DeactivateAccountState
    >(DeactivateAccountViewModel.new);
