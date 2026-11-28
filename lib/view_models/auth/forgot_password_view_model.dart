import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/auth_repository.dart';
import 'auth_messages.dart';
import 'auth_validators.dart';
import 'report_unexpected.dart';

/// Estado de "Recupera tu contraseña" (HU-04).
@immutable
class ForgotPasswordState {
  const ForgotPasswordState({
    this.isSending = false,
    this.emailError,
    this.errorMessage,
  });

  final bool isSending;
  final String? emailError;
  final String? errorMessage;
}

class ForgotPasswordViewModel extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  /// Pide el enlace. Devuelve true si la vista debe mostrar "Te enviamos el
  /// enlace", exista o no la cuenta (D73, D74).
  Future<bool> send(String email) async {
    if (state.isSending) return false;
    final cleanEmail = email.trim();
    final emailError = AuthValidators.email(cleanEmail);
    if (emailError != null) {
      state = ForgotPasswordState(emailError: emailError);
      return false;
    }
    state = const ForgotPasswordState(isSending: true);
    try {
      await ref.read(authRepositoryProvider).forgotPassword(cleanEmail);
      _set(const ForgotPasswordState());
      return true;
    } on ApiError catch (error) {
      _set(ForgotPasswordState(errorMessage: AuthMessages.general(error)));
      return false;
    } catch (error, stackTrace) {
      reportUnexpected(error, stackTrace, 'al pedir el enlace de contraseña');
      _set(const ForgotPasswordState(errorMessage: AuthMessages.unexpected));
      return false;
    }
  }

  void _set(ForgotPasswordState next) {
    if (ref.mounted) state = next;
  }
}

final forgotPasswordViewModelProvider =
    NotifierProvider.autoDispose<ForgotPasswordViewModel, ForgotPasswordState>(
      ForgotPasswordViewModel.new,
    );
