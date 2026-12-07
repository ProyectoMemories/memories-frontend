import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories/view_models/auth/login_notice.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/users/deactivate_account_view_model.dart';

import '../../repositories/fake_http_adapter.dart';
import '../auth/session_notifier_test.dart' show FakeAuthRepository;

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = FakeAuthRepository();
    container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        tokenStoreProvider.overrideWithValue(
          InMemoryTokenStore(const SessionTokens(accessToken: 'acceso')),
        ),
      ],
    );
    container.listen(sessionProvider, (_, _) {});
    await pumpEventQueue();
    container.listen(deactivateAccountViewModelProvider, (_, _) {});
  });

  DeactivateAccountViewModel viewModel() =>
      container.read(deactivateAccountViewModelProvider.notifier);
  DeactivateAccountState state() =>
      container.read(deactivateAccountViewModelProvider);
  String? fieldError() =>
      state().errors[DeactivateAccountField.currentPassword];

  test('desactiva, deja el aviso y la app queda sin sesión (RN-68)', () async {
    expect(container.read(sessionProvider), SessionStatus.signedIn);

    expect(await viewModel().deactivate('actual-123'), isTrue);

    expect(repository.deactivations, ['actual-123']);
    expect(container.read(loginNoticeProvider), accountDeactivatedNotice);
    expect(container.read(sessionProvider), SessionStatus.signedOut);
  });

  test('vacía: lo dice el campo y no llama a la API', () async {
    expect(await viewModel().deactivate(''), isFalse);

    expect(fieldError(), 'Escribe tu contraseña actual.');
    expect(repository.deactivations, isEmpty);
  });

  test('incorrecta: lo dice el campo y sigue con sesión', () async {
    repository.onDeactivateAccount = (_) async =>
        throw const ApiError(ApiErrorCode.currentPasswordIncorrect);

    expect(await viewModel().deactivate('otra'), isFalse);

    expect(fieldError(), 'La contraseña actual no es correcta.');
    expect(state().isSending, isFalse);
    expect(container.read(sessionProvider), SessionStatus.signedIn);
    expect(container.read(loginNoticeProvider), isNull);
  });

  test('demasiados intentos: mensaje general con la espera', () async {
    repository.onDeactivateAccount = (_) async => throw const ApiError(
      ApiErrorCode.tooManyRequests,
      retryAfter: Duration(seconds: 20),
    );

    await viewModel().deactivate('otra');

    expect(state().errorMessage, 'Demasiados intentos. Prueba en 20 segundos.');
  });

  test('sin conexión: mensaje general', () async {
    repository.onDeactivateAccount = (_) async =>
        throw const ApiError(ApiErrorCode.network);

    await viewModel().deactivate('actual-123');

    expect(
      state().errorMessage,
      'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
    );
  });

  test('un segundo toque mientras desactiva no hace nada', () async {
    final pending = Completer<void>();
    repository.onDeactivateAccount = (_) => pending.future;

    final first = viewModel().deactivate('actual-123');
    expect(await viewModel().deactivate('actual-123'), isFalse);
    pending.complete();

    expect(await first, isTrue);
    expect(repository.deactivations, ['actual-123']);
  });
}
