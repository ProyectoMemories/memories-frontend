import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aviso que Perfil muestra al volver de "Editar perfil" ("Perfil
/// actualizado", HU-02). Vive fuera de la ruta, igual que `loginNotice`.
class ProfileNotice extends Notifier<String?> {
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

final profileNoticeProvider = NotifierProvider<ProfileNotice, String?>(
  ProfileNotice.new,
);

const profileUpdatedNotice = 'Perfil actualizado';
