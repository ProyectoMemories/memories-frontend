import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/auth_repository.dart';
import '../form_status.dart';
import '../report_unexpected.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';
import 'login_notice.dart';
import 'session_notifier.dart';

enum ResetPasswordField { newPassword, repeated }

/// Estado de "Nueva contraseña" (`/reset-password?token=`, HU-04): el del
/// formulario más el enlace inválido y el cierre de la sesión abierta.
class ResetPasswordState extends FormStatus<ResetPasswordField> {
  const ResetPasswordState({
    this.isClosingSession = false,
    this.linkInvalid = false,
    super.isSending,
    super.errors,
    super.errorMessage,
  });

  /// Había una sesión abierta y se está cerrando antes de mostrar el
  /// formulario (D80).
  final bool isClosingSession;

  /// Sin token, vencido o ya usado: hay que pedir otro enlace.
  final bool linkInvalid;
}

class ResetPasswordViewModel extends Notifier<ResetPasswordState>
    with SetIfMounted {
  ResetPasswordViewModel(this._token);

  final String? _token;

  @override
  ResetPasswordState build() {
    final token = _token;
    if (token == null || token.isEmpty) {
      return const ResetPasswordState(linkInvalid: true);
    }
    // Con sesión abierta el enlace se abre igual, pero primero se cierra la
    // sesión: la contraseña nueva cerrará todas de todos modos (D80). Justo
    // después de construir: Riverpod no deja cambiar otro provider aquí.
    if (ref.read(sessionProvider) == SessionStatus.signedIn) {
      Future.microtask(_closeSession);
      return const ResetPasswordState(isClosingSession: true);
    }
    return const ResetPasswordState();
  }

  Future<void> _closeSession() async {
    if (!ref.mounted) return;
    final session = ref.read(sessionProvider.notifier);
    try {
      await session.logOut();
    } on ApiError {
      // Sin conexión los tokens locales ya se borraron y la sesión quedó
      // cerrada en el dispositivo; la del servidor la cierra el cambio.
    } catch (error, stackTrace) {
      reportUnexpected(
        error,
        stackTrace,
        'al cerrar la sesión antes de la contraseña nueva',
      );
    } finally {
      setIfMounted(const ResetPasswordState());
    }
  }

  /// Guarda la contraseña nueva. Devuelve true si la vista debe volver a
  /// Iniciar sesión, donde se verá "Contraseña cambiada. Inicia sesión.".
  Future<bool> save({
    required String newPassword,
    required String repeated,
  }) async {
    final token = _token;
    if (token == null || state.isSending || state.isClosingSession) {
      return false;
    }
    final newPasswordError = AuthValidators.newPassword(newPassword);
    final errors = {
      ResetPasswordField.newPassword: ?newPasswordError,
      // Solo se compara con una contraseña nueva válida.
      if (newPasswordError == null)
        ResetPasswordField.repeated: ?AuthValidators.repeatedPassword(
          newPassword,
          repeated,
        ),
    };
    if (errors.isNotEmpty) {
      state = ResetPasswordState(errors: errors);
      return false;
    }
    state = const ResetPasswordState(isSending: true);
    // Se leen antes del await: después el notifier podría ya no existir.
    final notice = ref.read(loginNoticeProvider.notifier);
    final auth = ref.read(authRepositoryProvider);
    final error = await callApi(
      () => auth.resetPassword(token: token, newPassword: newPassword),
      'al guardar la contraseña nueva',
    );
    if (error != null) {
      setIfMounted(_stateFor(error));
      return false;
    }
    notice.show(passwordChangedNotice);
    return true;
  }

  static ResetPasswordState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.expiredToken ||
        error.code == ApiErrorCode.invalidToken) {
      return const ResetPasswordState(linkInvalid: true);
    }
    final fieldError = AuthMessages.newPasswordField(error);
    if (fieldError != null) {
      return ResetPasswordState(
        errors: {ResetPasswordField.newPassword: fieldError},
      );
    }
    return ResetPasswordState(errorMessage: AuthMessages.general(error));
  }
}

final resetPasswordViewModelProvider = NotifierProvider.autoDispose
    .family<ResetPasswordViewModel, ResetPasswordState, String?>(
      ResetPasswordViewModel.new,
    );
