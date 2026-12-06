import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/auth_repository.dart';
import '../form_status.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';

enum ForgotPasswordField { email }

/// Estado de "Recupera tu contraseña" (HU-04).
typedef ForgotPasswordState = FormStatus<ForgotPasswordField>;

class ForgotPasswordViewModel extends Notifier<ForgotPasswordState>
    with SetIfMounted {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  /// Pide el enlace. Devuelve true si la vista debe mostrar "Te enviamos el
  /// enlace", exista o no la cuenta (D73, D74).
  Future<bool> send(String email) async {
    if (state.isSending) return false;
    final cleanEmail = email.trim();
    final emailError = AuthValidators.email(cleanEmail);
    if (emailError != null) {
      state = ForgotPasswordState(
        errors: {ForgotPasswordField.email: emailError},
      );
      return false;
    }
    state = const ForgotPasswordState.sending();
    final auth = ref.read(authRepositoryProvider);
    final error = await callApi(
      () => auth.forgotPassword(cleanEmail),
      'al pedir el enlace de contraseña',
    );
    setIfMounted(
      error == null
          ? const ForgotPasswordState()
          : ForgotPasswordState.failed(AuthMessages.general(error)),
    );
    return error == null;
  }
}

final forgotPasswordViewModelProvider =
    NotifierProvider.autoDispose<ForgotPasswordViewModel, ForgotPasswordState>(
      ForgotPasswordViewModel.new,
    );
