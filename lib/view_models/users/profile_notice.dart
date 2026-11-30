import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_notifier.dart';

/// Aviso que Perfil muestra al volver de "Editar perfil" ("Perfil
/// actualizado", HU-02). Vive fuera de la ruta, igual que `loginNotice`.
class ProfileNotice extends Notifier<String?> {
  @override
  String? build() {
    // Al cambiar la sesión se borra: un aviso que no llegó a mostrarse no
    // pasa a la cuenta siguiente.
    ref.watch(sessionProvider);
    return null;
  }

  void show(String message) => state = message;

  /// Devuelve el aviso y lo borra: se muestra una sola vez.
  String? take() {
    final message = state;
    state = null;
    return message;
  }

  /// Avisa también si el mismo texto ya estaba (no se llegó a tomar): si no,
  /// Perfil no se enteraría del segundo guardado.
  @override
  bool updateShouldNotify(String? previous, String? next) => next != null;
}

final profileNoticeProvider = NotifierProvider<ProfileNotice, String?>(
  ProfileNotice.new,
);

const profileUpdatedNotice = 'Perfil actualizado';
