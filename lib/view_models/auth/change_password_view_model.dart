import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../form_status.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';
import 'login_notice.dart';
import 'session_notifier.dart';

enum ChangePasswordField { current, newPassword, repeated }

/// Estado de "Cambiar contraseña" (HU-05).
typedef ChangePasswordState = FormStatus<ChangePasswordField>;

class ChangePasswordViewModel extends Notifier<ChangePasswordState>
    with SetIfMounted {
  @override
  ChangePasswordState build() => const ChangePasswordState();

  /// Cambia la contraseña. Si sale bien, la API cierra todas las sesiones
  /// (D73): la app queda sin sesión y el router lleva a Iniciar sesión, que
  /// muestra "Contraseña cambiada. Inicia sesión.".
  Future<bool> save({
    required String currentPassword,
    required String newPassword,
    required String repeated,
  }) async {
    if (state.isSending) return false;
    final errors = _validate(currentPassword, newPassword, repeated);
    if (errors.isNotEmpty) {
      state = ChangePasswordState(errors: errors);
      return false;
    }
    state = const ChangePasswordState.sending();
    // Se leen antes del await: después el notifier podría ya no existir.
    final notice = ref.read(loginNoticeProvider.notifier);
    final session = ref.read(sessionProvider.notifier);
    final error = await callApi(
      () => session.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
      'al cambiar la contraseña',
    );
    if (error != null) {
      setIfMounted(_stateFor(error));
      return false;
    }
    // La sesión ya pasó a "sin sesión", pero el router recién lleva al login
    // en el próximo cuadro: el aviso llega antes de que lo lea.
    notice.show(passwordChangedNotice);
    return true;
  }

  static Map<ChangePasswordField, String> _validate(
    String currentPassword,
    String newPassword,
    String repeated,
  ) {
    final newError = AuthValidators.newPassword(newPassword);
    return {
      if (currentPassword.isEmpty)
        ChangePasswordField.current: 'Escribe tu contraseña actual.',
      ChangePasswordField.newPassword: ?newError,
      // Solo se compara con una contraseña nueva válida.
      if (newError == null)
        ChangePasswordField.repeated: ?AuthValidators.repeatedPassword(
          newPassword,
          repeated,
        ),
    };
  }

  static ChangePasswordState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.currentPasswordIncorrect) {
      return const ChangePasswordState(
        errors: {
          ChangePasswordField.current: 'La contraseña actual no es correcta.',
        },
      );
    }
    final fieldError = AuthMessages.newPasswordField(error);
    if (fieldError != null) {
      return ChangePasswordState(
        errors: {ChangePasswordField.newPassword: fieldError},
      );
    }
    return ChangePasswordState.failed(AuthMessages.general(error));
  }
}

final changePasswordViewModelProvider =
    NotifierProvider.autoDispose<ChangePasswordViewModel, ChangePasswordState>(
      ChangePasswordViewModel.new,
    );
