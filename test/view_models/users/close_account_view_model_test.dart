import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories/view_models/auth/login_notice.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/users/close_account_view_model.dart';
import 'package:memories/view_models/users/deactivate_account_view_model.dart';
import 'package:memories/view_models/users/delete_account_view_model.dart';

import '../../repositories/fake_http_adapter.dart';
import '../auth/session_notifier_test.dart' show FakeAuthRepository;

/// Desactivar (HU-03) y eliminar (HU-04) comparten la lógica: cada caso
/// corre las mismas pruebas con su provider, su llamada y su aviso.
class _Closure {
  const _Closure(this.name, this.provider, this.notice, this.calls, this.stub);

  final String name;
  final NotifierProvider<CloseAccountViewModel, CloseAccountState> provider;
  final String notice;
  final List<String> Function(FakeAuthRepository) calls;
  final void Function(FakeAuthRepository, Future<void> Function(String)) stub;
}

final _closures = [
  _Closure(
    'desactivar',
    deactivateAccountViewModelProvider,
    accountDeactivatedNotice,
    (r) => r.deactivations,
    (r, f) => r.onDeactivateAccount = f,
  ),
  _Closure(
    'eliminar',
    deleteAccountViewModelProvider,
    accountDeletionNotice,
    (r) => r.deletions,
    (r, f) => r.onDeleteAccount = f,
  ),
];

void main() {
  for (final closure in _closures) {
    group(closure.name, () => _closeAccountTests(closure));
  }
}

void _closeAccountTests(_Closure closure) {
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
    container.listen(closure.provider, (_, _) {});
  });

  CloseAccountViewModel viewModel() =>
      container.read(closure.provider.notifier);
  CloseAccountState state() => container.read(closure.provider);
  String? fieldError() => state().errors[CloseAccountField.currentPassword];
  List<String> calls() => closure.calls(repository);

  test('sale bien: deja el aviso y la app queda sin sesión', () async {
    expect(container.read(sessionProvider), SessionStatus.signedIn);

    expect(await viewModel().submit('actual-123'), isTrue);

    expect(calls(), ['actual-123']);
    expect(container.read(loginNoticeProvider), closure.notice);
    expect(container.read(sessionProvider), SessionStatus.signedOut);
  });

  test('vacía: lo dice el campo y no llama a la API', () async {
    expect(await viewModel().submit(''), isFalse);

    expect(fieldError(), 'Escribe tu contraseña actual.');
    expect(calls(), isEmpty);
  });

  test('incorrecta: lo dice el campo y sigue con sesión', () async {
    closure.stub(
      repository,
      (_) async => throw const ApiError(ApiErrorCode.currentPasswordIncorrect),
    );

    expect(await viewModel().submit('otra'), isFalse);

    expect(fieldError(), 'La contraseña actual no es correcta.');
    expect(state().isSending, isFalse);
    expect(container.read(sessionProvider), SessionStatus.signedIn);
    expect(container.read(loginNoticeProvider), isNull);
  });

  test('demasiados intentos: mensaje general con la espera', () async {
    closure.stub(
      repository,
      (_) async => throw const ApiError(
        ApiErrorCode.tooManyRequests,
        retryAfter: Duration(seconds: 20),
      ),
    );

    await viewModel().submit('otra');

    expect(state().errorMessage, 'Demasiados intentos. Prueba en 20 segundos.');
  });

  test('sin conexión: mensaje general', () async {
    closure.stub(
      repository,
      (_) async => throw const ApiError(ApiErrorCode.network),
    );

    await viewModel().submit('actual-123');

    expect(
      state().errorMessage,
      'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
    );
  });

  test('un segundo toque mientras espera no hace nada', () async {
    final pending = Completer<void>();
    closure.stub(repository, (_) => pending.future);

    final first = viewModel().submit('actual-123');
    expect(await viewModel().submit('actual-123'), isFalse);
    pending.complete();

    expect(await first, isTrue);
    expect(calls(), ['actual-123']);
  });
}
