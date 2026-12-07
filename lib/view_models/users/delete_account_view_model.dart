import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_notifier.dart';
import 'close_account_view_model.dart';

/// Aviso de Iniciar sesión después de pedir la eliminación (RN-14).
const accountDeletionNotice =
    'Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión antes.';

/// Hoja "¿Eliminar tu cuenta?" (HU-04, D88).
class DeleteAccountViewModel extends CloseAccountViewModel {
  @override
  String get notice => accountDeletionNotice;

  @override
  String get failureContext => 'al eliminar la cuenta';

  @override
  Future<void> send(SessionNotifier session, String currentPassword) =>
      session.deleteAccount(currentPassword);
}

final deleteAccountViewModelProvider =
    NotifierProvider.autoDispose<DeleteAccountViewModel, CloseAccountState>(
      DeleteAccountViewModel.new,
    );
