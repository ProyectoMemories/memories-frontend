import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aviso que Iniciar sesión muestra al abrirse ("Contraseña cambiada. Inicia
/// sesión."). Vive fuera de la ruta porque al cambiar la contraseña el router
/// lleva solo a `/login`, sin `extra`.
class LoginNotice extends Notifier<String?> {
  @override
  String? build() => null;

  void show(String message) => state = message;

  /// Devuelve el aviso y lo borra: se muestra una sola vez.
  String? take() {
    final message = state;
    state = null;
    return message;
  }
}

final loginNoticeProvider = NotifierProvider<LoginNotice, String?>(
  LoginNotice.new,
);

/// Texto del aviso al terminar de cambiar o recuperar la contraseña (HU-04,
/// HU-05).
const passwordChangedNotice = 'Contraseña cambiada. Inicia sesión.';
