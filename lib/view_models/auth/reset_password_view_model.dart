import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/auth_repository.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';
import 'login_notice.dart';
import 'report_unexpected.dart';
import 'session_notifier.dart';

/// Estado de "Nueva contraseña" (`/reset-password?token=`, HU-04).
@immutable
class ResetPasswordState {
  const ResetPasswordState({
    this.isClosingSession = false,
    this.isSaving = false,
    this.linkInvalid = false,
    this.newPasswordError,
    this.repeatedError,
    this.errorMessage,
  });

  /// Había una sesión abierta y se está cerrando antes de mostrar el
  /// formulario (D80).
  final bool isClosingSession;
  final bool isSaving;

  /// Sin token, vencido o ya usado: hay que pedir otro enlace.
  final bool linkInvalid;
  final String? newPasswordError;
  final String? repeatedError;
  final String? errorMessage;
}

class ResetPasswordViewModel extends Notifier<ResetPasswordState> {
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
      _set(const ResetPasswordState());
    }
  }

  /// Guarda la contraseña nueva. Devuelve true si la vista debe volver a
  /// Iniciar sesión, donde se verá "Contraseña cambiada. Inicia sesión.".
  Future<bool> save({
    required String newPassword,
    required String repeated,
  }) async {
    final token = _token;
    if (token == null || state.isSaving || state.isClosingSession) {
      return false;
    }
    final newPasswordError = AuthValidators.newPassword(newPassword);
    final repeatedError = newPasswordError == null
        ? AuthValidators.repeatedPassword(newPassword, repeated)
        : null;
    if (newPasswordError != null || repeatedError != null) {
      state = ResetPasswordState(
        newPasswordError: newPasswordError,
        repeatedError: repeatedError,
      );
      return false;
    }
    state = const ResetPasswordState(isSaving: true);
    // Se lee antes del await: después el notifier podría ya no existir.
    final notice = ref.read(loginNoticeProvider.notifier);
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(token: token, newPassword: newPassword);
      notice.show(passwordChangedNotice);
      return true;
    } on ApiError catch (error) {
      _set(_stateFor(error));
      return false;
    } catch (error, stackTrace) {
      reportUnexpected(error, stackTrace, 'al guardar la contraseña nueva');
      _set(const ResetPasswordState(errorMessage: AuthMessages.unexpected));
      return false;
    }
  }

  static ResetPasswordState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.expiredToken ||
        error.code == ApiErrorCode.invalidToken) {
      return const ResetPasswordState(linkInvalid: true);
    }
    final fieldError = AuthMessages.newPasswordField(error);
    if (fieldError != null) {
      return ResetPasswordState(newPasswordError: fieldError);
    }
    return ResetPasswordState(errorMessage: AuthMessages.general(error));
  }

  void _set(ResetPasswordState next) {
    if (ref.mounted) state = next;
  }
}

final resetPasswordViewModelProvider = NotifierProvider.autoDispose
    .family<ResetPasswordViewModel, ResetPasswordState, String?>(
      ResetPasswordViewModel.new,
    );
