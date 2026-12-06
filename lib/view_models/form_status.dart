import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/api_error.dart';
import 'auth/report_unexpected.dart';

/// Estado de un formulario, igual en todas las pantallas (specs/clean-code
/// HU-02). [F] es el `enum` con los campos de ese formulario.
@immutable
class FormStatus<F extends Enum> {
  const FormStatus({
    this.isSending = false,
    this.errors = const {},
    this.errorMessage,
  });

  /// Enviando: campos, atrás y botón quedan quietos hasta que responda.
  const FormStatus.sending() : this(isSending: true);

  /// Falló algo que no es de un campo (sin conexión, demasiados intentos…).
  const FormStatus.failed(String message) : this(errorMessage: message);

  final bool isSending;

  /// Error de cada campo, para mostrarlo bajo él.
  final Map<F, String> errors;

  /// Error que no es de un campo.
  final String? errorMessage;

  bool get hasFieldErrors => errors.isNotEmpty;
}

/// Corre [request] y devuelve el error de la API, o null si salió bien. Un
/// fallo que no es de la API (un error de programación) se reporta con
/// [when] y llega como `unknown`, que se muestra como "Algo salió mal".
Future<ApiError?> callApi(Future<void> Function() request, String when) async {
  try {
    await request();
    return null;
  } on ApiError catch (error) {
    return error;
  } catch (error, stackTrace) {
    reportUnexpected(error, stackTrace, when);
    return const ApiError(ApiErrorCode.unknown);
  }
}

/// Cambia el estado solo si el ViewModel sigue vivo: después de un `await`
/// la persona pudo haber salido de la pantalla.
mixin SetIfMounted<S> on Notifier<S> {
  void setIfMounted(S next) {
    if (ref.mounted) state = next;
  }
}
