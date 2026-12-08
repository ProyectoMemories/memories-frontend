import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/admin_repository.dart';
import '../../repositories/api_error.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'accounts_view_model.dart';

/// Lo escrito confirma la suspensión si es el usuario, con o sin "@", sin
/// importar mayúsculas ni espacios a los lados.
bool confirmsUsername(String typed, String username) {
  var text = typed.trim().toLowerCase();
  if (text.startsWith('@')) text = text.substring(1);
  return text == username.toLowerCase();
}

/// La hoja no tiene campos: solo el botón y su mensaje de error.
enum AccountActionField { account }

typedef AccountActionState = FormStatus<AccountActionField>;

/// Hoja de una cuenta en Administración: suspender o levantar la suspensión
/// (HU-09 de users, RN-16, RN-17).
class AccountActionViewModel extends Notifier<AccountActionState>
    with SetIfMounted {
  @override
  AccountActionState build() => const AccountActionState();

  /// Suspende o levanta según el estado de [account]. Devuelve el texto del
  /// aviso si salió bien; null si falló o ya estaba enviando.
  Future<String?> submit(Account account) async {
    if (state.isSending) return null;
    state = const AccountActionState.sending();
    final repository = ref.read(adminRepositoryProvider);
    final accounts = ref.read(accountsViewModelProvider.notifier);
    final suspending = account.state != AccountState.suspended;
    final error = await callApi(
      () => suspending
          ? repository.suspend(account.id)
          : repository.liftSuspension(account.id),
      suspending ? 'al suspender una cuenta' : 'al levantar una suspensión',
    );
    if (error == null || error.code == ApiErrorCode.notFound) {
      // La lista muestra el estado nuevo, o deja de mostrar la que ya no está.
      accounts.reload();
    }
    if (error != null) {
      setIfMounted(AccountActionState.failed(_message(error)));
      return null;
    }
    setIfMounted(const AccountActionState());
    return suspending ? 'Cuenta suspendida' : 'Suspensión levantada';
  }

  static String _message(ApiError error) => switch (error.code) {
    ApiErrorCode.notFound => 'Esa cuenta ya no existe.',
    ApiErrorCode.cannotSuspendSuperuser =>
      'No se puede suspender a un superusuario.',
    ApiErrorCode.accountPendingDeletion =>
      'Esa cuenta se eliminará: no se puede suspender.',
    _ => AuthMessages.general(error),
  };
}

final accountActionViewModelProvider =
    NotifierProvider.autoDispose<AccountActionViewModel, AccountActionState>(
      AccountActionViewModel.new,
    );
