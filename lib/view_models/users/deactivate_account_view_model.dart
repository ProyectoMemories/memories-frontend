import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_notifier.dart';
import 'close_account_view_model.dart';

/// Aviso de Iniciar sesión después de desactivar (RN-68).
const accountDeactivatedNotice =
    'Tu cuenta está desactivada. Para volver, inicia sesión.';

/// Hoja "¿Desactivar tu cuenta?" (HU-03, D87).
class DeactivateAccountViewModel extends CloseAccountViewModel {
  @override
  String get notice => accountDeactivatedNotice;

  @override
  String get failureContext => 'al desactivar la cuenta';

  @override
  Future<void> send(SessionNotifier session, String currentPassword) =>
      session.deactivateAccount(currentPassword);
}

final deactivateAccountViewModelProvider =
    NotifierProvider.autoDispose<DeactivateAccountViewModel, CloseAccountState>(
      DeactivateAccountViewModel.new,
    );
