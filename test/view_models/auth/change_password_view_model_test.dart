import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories/view_models/auth/change_password_view_model.dart';
import 'package:memories/view_models/auth/login_notice.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../repositories/fake_http_adapter.dart';
import 'session_notifier_test.dart' show FakeAuthRepository;

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;
  late List<(String, String)> changes;

  setUp(() async {
    repository = FakeAuthRepository();
    changes = [];
    repository.onChangePassword = (current, password) async =>
        changes.add((current, password));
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
    container.listen(changePasswordViewModelProvider, (_, _) {});
  });

  ChangePasswordViewModel viewModel() =>
      container.read(changePasswordViewModelProvider.notifier);
  ChangePasswordState state() =>
      container.read(changePasswordViewModelProvider);

  Future<bool> save({
    String current = 'actual-123',
    String newPassword = 'nueva-clave-1',
    String? repeated,
  }) => viewModel().save(
    currentPassword: current,
    newPassword: newPassword,
    repeated: repeated ?? newPassword,
  );

  test('cambia, deja el aviso y la app queda sin sesión (D73)', () async {
    expect(container.read(sessionProvider), SessionStatus.signedIn);

    expect(await save(), isTrue);

    expect(changes, [('actual-123', 'nueva-clave-1')]);
    expect(container.read(loginNoticeProvider), passwordChangedNotice);
    expect(container.read(sessionProvider), SessionStatus.signedOut);
  });

  test('campos vacíos, cortos o distintos: los marca sin llamar', () async {
    expect(await save(current: ''), isFalse);
    expect(
      state().errors[ChangePasswordField.current],
      'Escribe tu contraseña actual.',
    );

    expect(await save(newPassword: 'corta'), isFalse);
    expect(state().errors[ChangePasswordField.current], isNull);
    expect(
      state().errors[ChangePasswordField.newPassword],
      'Usa de 8 a 64 caracteres.',
    );

    expect(await save(repeated: 'otra-clave-1'), isFalse);
    expect(
      state().errors[ChangePasswordField.repeated],
      'Las contraseñas no coinciden.',
    );
    expect(changes, isEmpty);
  });

  test('actual incorrecta: en su campo y sigue con sesión', () async {
    repository.onChangePassword = (_, _) async =>
        throw const ApiError(ApiErrorCode.currentPasswordIncorrect);

    expect(await save(), isFalse);

    expect(
      state().errors[ChangePasswordField.current],
      'La contraseña actual no es correcta.',
    );
    expect(container.read(sessionProvider), SessionStatus.signedIn);
    expect(container.read(loginNoticeProvider), isNull);
  });

  test('contraseña nueva muy común: en su campo', () async {
    repository.onChangePassword = (_, _) async =>
        throw const ApiError(ApiErrorCode.passwordTooCommon);

    await save();

    expect(
      state().errors[ChangePasswordField.newPassword],
      'Es una contraseña muy común; elige otra.',
    );
  });

  test('demasiados intentos: mensaje con los segundos', () async {
    repository.onChangePassword = (_, _) async => throw const ApiError(
      ApiErrorCode.tooManyRequests,
      retryAfter: Duration(seconds: 20),
    );

    await save();

    expect(state().errorMessage, 'Demasiados intentos. Prueba en 20 segundos.');
  });

  test('mientras guarda, otro toque no envía otra vez', () async {
    final pending = Completer<void>();
    repository.onChangePassword = (current, password) {
      changes.add((current, password));
      return pending.future;
    };

    final first = save();
    expect(await save(), isFalse);
    pending.complete();
    await first;
    expect(changes, hasLength(1));
  });
}
