import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/session/session_expired_signal.dart';
import '../../repositories/session/token_store.dart';
import '../report_unexpected.dart';

/// Estado de la sesión de la app. Decide qué rutas se ven (design.md §4).
enum SessionStatus { checking, signedIn, signedOut }

class SessionNotifier extends Notifier<SessionStatus> {
  @override
  SessionStatus build() {
    ref.listen(sessionExpiredSignalProvider, (_, _) => sessionExpired());
    _restore();
    return SessionStatus.checking;
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> logIn({
    required String identifier,
    required String password,
  }) async {
    await _repository.login(identifier: identifier, password: password);
    _set(SessionStatus.signedIn);
  }

  /// Revoca la sesión y sale, aunque la API falle: el repositorio ya borró
  /// los tokens locales. El error sigue para que la pantalla decida.
  Future<void> logOut() async {
    try {
      await _repository.logout();
    } finally {
      _set(SessionStatus.signedOut);
    }
  }

  /// Cambia la contraseña (HU-05). La API cierra todas las sesiones,
  /// también esta (D73): la app queda sin sesión y vuelve a Iniciar sesión.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    _set(SessionStatus.signedOut);
  }

  /// Desactiva la cuenta (HU-03 de users, RN-68). Como al cambiar la
  /// contraseña, la app queda sin sesión y vuelve a Iniciar sesión.
  Future<void> deactivateAccount(String currentPassword) async {
    await _repository.deactivateAccount(currentPassword);
    _set(SessionStatus.signedOut);
  }

  /// Pide eliminar la cuenta (HU-04 de users, RN-14): igual que desactivar,
  /// la app queda sin sesión.
  Future<void> deleteAccount(String currentPassword) async {
    await _repository.deleteAccount(currentPassword);
    _set(SessionStatus.signedOut);
  }

  /// La renovación falló porque la sesión ya no vale (la llama el
  /// interceptor). Los tokens ya están borrados.
  void sessionExpired() => _set(SessionStatus.signedOut);

  /// Al abrir la app: en Android los tokens siguen guardados; en web el de
  /// acceso se perdió al recargar y se pide otro con la cookie (HU-06).
  Future<void> _restore() async {
    // Se leen antes del primer await: después el notifier podría ya no
    // existir (Riverpod 3 no deja usar ref entonces).
    final tokenStore = ref.read(tokenStoreProvider);
    final repository = _repository;
    try {
      if (await tokenStore.read() != null) return _set(SessionStatus.signedIn);
      await repository.refresh();
      _set(SessionStatus.signedIn);
    } on ApiError {
      // Sin cookie válida, o sin conexión en web: hay que iniciar sesión.
      _set(SessionStatus.signedOut);
    } catch (error, stackTrace) {
      // Por ejemplo, un Keystore dañado: sin esto la app se quedaría en
      // "comprobando" para siempre.
      reportUnexpected(error, stackTrace, 'al recuperar la sesión');
      _set(SessionStatus.signedOut);
    }
  }

  void _set(SessionStatus status) {
    if (ref.mounted) state = status;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionStatus>(
  SessionNotifier.new,
);
