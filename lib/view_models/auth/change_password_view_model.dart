import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';
import 'login_notice.dart';
import 'report_unexpected.dart';
import 'session_notifier.dart';

/// Estado de "Cambiar contraseña" (HU-05).
@immutable
class ChangePasswordState {
  const ChangePasswordState({
    this.isSaving = false,
    this.currentPasswordError,
    this.newPasswordError,
    this.repeatedError,
    this.errorMessage,
  });

  final bool isSaving;
  final String? currentPasswordError;
  final String? newPasswordError;
  final String? repeatedError;
  final String? errorMessage;
}

class ChangePasswordViewModel extends Notifier<ChangePasswordState> {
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
    if (state.isSaving) return false;
    final errors = _validate(currentPassword, newPassword, repeated);
    if (errors != null) {
      state = errors;
      return false;
    }
    state = const ChangePasswordState(isSaving: true);
    // Se leen antes del await: después el notifier podría ya no existir.
    final notice = ref.read(loginNoticeProvider.notifier);
    final session = ref.read(sessionProvider.notifier);
    try {
      await session.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      // La sesión ya pasó a "sin sesión", pero el router recién lleva al
      // login en el próximo cuadro: el aviso llega antes de que lo lea.
      notice.show(passwordChangedNotice);
      return true;
    } on ApiError catch (error) {
      _set(_stateFor(error));
      return false;
    } catch (error, stackTrace) {
      reportUnexpected(error, stackTrace, 'al cambiar la contraseña');
      _set(const ChangePasswordState(errorMessage: AuthMessages.unexpected));
      return false;
    }
  }

  static ChangePasswordState? _validate(
    String currentPassword,
    String newPassword,
    String repeated,
  ) {
    final currentError = currentPassword.isEmpty
        ? 'Escribe tu contraseña actual.'
        : null;
    final newError = AuthValidators.newPassword(newPassword);
    final repeatedError = newError == null
        ? AuthValidators.repeatedPassword(newPassword, repeated)
        : null;
    if (currentError == null && newError == null && repeatedError == null) {
      return null;
    }
    return ChangePasswordState(
      currentPasswordError: currentError,
      newPasswordError: newError,
      repeatedError: repeatedError,
    );
  }

  static ChangePasswordState _stateFor(ApiError error) {
    if (error.code == ApiErrorCode.currentPasswordIncorrect) {
      return const ChangePasswordState(
        currentPasswordError: 'La contraseña actual no es correcta.',
      );
    }
    final fieldError = AuthMessages.newPasswordField(error);
    if (fieldError != null) {
      return ChangePasswordState(newPasswordError: fieldError);
    }
    return ChangePasswordState(errorMessage: AuthMessages.general(error));
  }

  void _set(ChangePasswordState next) {
    if (ref.mounted) state = next;
  }
}

final changePasswordViewModelProvider =
    NotifierProvider.autoDispose<ChangePasswordViewModel, ChangePasswordState>(
      ChangePasswordViewModel.new,
    );
