import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/auth_repository.dart';
import '../form_status.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';

/// El correo solo se pide cuando no llegó desde el registro.
enum CheckEmailField { email }

/// Estado de "Revisa tu correo" (HU-03).
typedef CheckEmailState = FormStatus<CheckEmailField>;

class CheckEmailViewModel extends Notifier<CheckEmailState> with SetIfMounted {
  @override
  CheckEmailState build() => const CheckEmailState();

  /// Reenvía el enlace. Devuelve true si la vista debe mostrar "Correo
  /// reenviado". La API responde igual exista o no la cuenta (D74).
  Future<bool> resend(String email) async {
    if (state.isSending) return false;
    final cleanEmail = email.trim();
    final emailError = AuthValidators.email(cleanEmail);
    if (emailError != null) {
      state = CheckEmailState(errors: {CheckEmailField.email: emailError});
      return false;
    }
    state = const CheckEmailState.sending();
    final auth = ref.read(authRepositoryProvider);
    final error = await callApi(
      () => auth.resendVerification(cleanEmail),
      'al reenviar el correo',
    );
    setIfMounted(
      error == null
          ? const CheckEmailState()
          : CheckEmailState.failed(AuthMessages.general(error)),
    );
    return error == null;
  }
}

final checkEmailViewModelProvider =
    NotifierProvider.autoDispose<CheckEmailViewModel, CheckEmailState>(
      CheckEmailViewModel.new,
    );
