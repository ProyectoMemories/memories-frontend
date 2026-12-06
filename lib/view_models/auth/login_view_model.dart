import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../form_status.dart';
import 'auth_messages.dart';
import 'session_notifier.dart';

enum LoginField { identifier, password }

/// Estado de la pantalla Iniciar sesión (design.md §4): el del formulario
/// más la cuenta sin verificar y el anuncio de la cuenta regresiva.
class LoginState extends FormStatus<LoginField> {
  const LoginState({
    super.isSending,
    super.errors,
    super.errorMessage,
    this._errorAnnouncement,
    this.unverified = false,
    this.unverifiedEmail,
  });

  /// Lo que anuncia el lector de pantalla. En la cuenta regresiva se queda
  /// con el primer mensaje: si cambiara cada segundo, lo anunciaría cada
  /// segundo.
  String? get errorAnnouncement => _errorAnnouncement ?? errorMessage;
  final String? _errorAnnouncement;

  /// La cuenta existe pero falta verificar el correo: la vista lleva a
  /// "Revisa tu correo" (HU-01).
  final bool unverified;

  /// El correo para reenviar el enlace, si se entró con correo. Con nombre
  /// de usuario la app no lo conoce y "Revisa tu correo" lo pide.
  final String? unverifiedEmail;
}

class LoginViewModel extends Notifier<LoginState> {
  Timer? _countdown;

  @override
  LoginState build() {
    ref.onDispose(_stopCountdown);
    return const LoginState();
  }

  /// Inicia sesión. Si sale bien, `SessionNotifier` pasa a "con sesión" y el
  /// router lleva a Inicio; esta pantalla no navega.
  Future<void> submit({
    required String identifier,
    required String password,
  }) async {
    // El botón ya no acepta toques mientras espera; esto cubre el Enter.
    if (state.isSending) return;
    _stopCountdown();
    final errors = {
      if (identifier.trim().isEmpty)
        LoginField.identifier: 'Escribe tu correo o nombre de usuario.',
      if (password.isEmpty) LoginField.password: 'Escribe tu contraseña.',
    };
    if (errors.isNotEmpty) {
      state = LoginState(errors: errors);
      return;
    }
    state = const LoginState(isSending: true);
    final session = ref.read(sessionProvider.notifier);
    // Un fallo que no es de la API (por ejemplo, el Keystore al guardar los
    // tokens) llega como unknown: el botón no se queda cargando.
    final error = await callApi(
      // La contraseña va tal cual: un espacio puede ser parte de ella.
      () => session.logIn(identifier: identifier.trim(), password: password),
      'al iniciar sesión',
    );
    if (!ref.mounted) return;
    if (error == null) {
      state = const LoginState();
    } else {
      _showError(error, identifier.trim());
    }
  }

  void _showError(ApiError error, String typedIdentifier) {
    if (error.code == ApiErrorCode.emailNotVerified) {
      state = LoginState(
        unverified: true,
        unverifiedEmail: typedIdentifier.contains('@') ? typedIdentifier : null,
      );
      return;
    }
    state = LoginState(errorMessage: _messageFor(error));
    final seconds = error.retryAfter?.inSeconds;
    if (error.code == ApiErrorCode.tooManyRequests &&
        seconds != null &&
        seconds > 0) {
      _startCountdown(seconds);
    }
  }

  /// "Prueba en N segundos" baja de uno en uno y desaparece en cero, cuando
  /// ya se puede volver a intentar.
  void _startCountdown(int seconds) {
    final announcement = state.errorMessage;
    var remaining = seconds;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining--;
      if (remaining <= 0) {
        _stopCountdown();
        state = const LoginState();
        return;
      }
      state = LoginState(
        errorMessage: AuthMessages.tooManyRequests(
          Duration(seconds: remaining),
        ),
        errorAnnouncement: announcement,
      );
    });
  }

  void _stopCountdown() {
    _countdown?.cancel();
    _countdown = null;
  }

  static String _messageFor(ApiError error) {
    return switch (error.code) {
      ApiErrorCode.invalidCredentials =>
        'El usuario o la contraseña no son correctos.',
      ApiErrorCode.accountSuspended => 'Esta cuenta está suspendida.',
      _ => AuthMessages.general(error),
    };
  }
}

final loginViewModelProvider =
    NotifierProvider.autoDispose<LoginViewModel, LoginState>(
      LoginViewModel.new,
    );
