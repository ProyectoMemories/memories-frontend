import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/admin_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/users/account_action_view_model.dart';
import 'package:memories/view_models/users/accounts_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'admin_fakes.dart';

void main() {
  late FakeAdminRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = FakeAdminRepository();
    container = ProviderContainer.test(
      overrides: [
        adminRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    // Como en la app: la lista está abierta debajo de la hoja.
    container
      ..listen(accountsViewModelProvider, (_, _) {})
      ..listen(accountActionViewModelProvider, (_, _) {});
    await container.read(accountsViewModelProvider.future);
  });

  AccountActionViewModel viewModel() =>
      container.read(accountActionViewModelProvider.notifier);

  AccountActionState state() => container.read(accountActionViewModelProvider);

  Future<void> listReloaded() async {
    await container.read(accountsViewModelProvider.future);
    expect(repository.listCalls, hasLength(2));
  }

  test('suspende, avisa y recarga la lista', () async {
    final notice = await viewModel().submit(account('ana'));

    expect(notice, 'Cuenta suspendida');
    expect(repository.actions, ['suspend id-ana']);
    expect(state().errorMessage, isNull);
    await listReloaded();
  });

  test('con una cuenta suspendida, levanta la suspensión', () async {
    final notice = await viewModel().submit(
      account('ana', state: AccountState.suspended),
    );

    expect(notice, 'Suspensión levantada');
    expect(repository.actions, ['lift id-ana']);
    await listReloaded();
  });

  test('un doble toque manda una sola petición', () async {
    repository.actionGate = Completer<void>();

    final first = viewModel().submit(account('ana'));
    expect(state().isSending, isTrue);
    expect(await viewModel().submit(account('ana')), isNull);
    repository.actionGate!.complete();

    expect(await first, 'Cuenta suspendida');
    expect(repository.actions, hasLength(1));
  });

  for (final (code, message) in [
    (
      ApiErrorCode.cannotSuspendSuperuser,
      'No se puede suspender a un superusuario.',
    ),
    (
      ApiErrorCode.accountPendingDeletion,
      'Esa cuenta se eliminará: no se puede suspender.',
    ),
    (ApiErrorCode.network, AuthMessages.network),
  ]) {
    test('error ${code.name}: mensaje en la hoja y la lista igual', () async {
      repository.actionError = ApiError(code);

      expect(await viewModel().submit(account('ana')), isNull);

      expect(state().errorMessage, message);
      expect(state().isSending, isFalse);
      expect(repository.listCalls, hasLength(1));
    });
  }

  test('la cuenta ya no existe: mensaje y la lista se recarga', () async {
    repository.actionError = const ApiError(ApiErrorCode.notFound);

    expect(await viewModel().submit(account('ana')), isNull);

    expect(state().errorMessage, 'Esa cuenta ya no existe.');
    await listReloaded();
  });
}
