import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/view_models/auth/login_notice.dart';
import 'package:memories/view_models/auth/reset_password_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'session_notifier_test.dart' show FakeAuthRepository;

/// Sesión falsa que cuenta los logout.
class _CountingSession extends FakeSessionNotifier {
  _CountingSession(super.initial);

  int logouts = 0;

  @override
  Future<void> logOut() async {
    logouts++;
    emit(SessionStatus.signedOut);
  }
}

void main() {
  late FakeAuthRepository repository;
  late List<(String, String)> resets;
  late _CountingSession session;

  ProviderContainer buildContainer({
    SessionStatus status = SessionStatus.signedOut,
  }) {
    session = _CountingSession(status);
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => session),
      ],
    );
    return container;
  }

  setUp(() {
    repository = FakeAuthRepository();
    resets = [];
    repository.onResetPassword = (token, password) async =>
        resets.add((token, password));
  });

  ResetPasswordState watch(ProviderContainer container, String? token) {
    container.listen(resetPasswordViewModelProvider(token), (_, _) {});
    return container.read(resetPasswordViewModelProvider(token));
  }

  ResetPasswordViewModel viewModel(ProviderContainer container, String? t) =>
      container.read(resetPasswordViewModelProvider(t).notifier);

  test('guarda con el token y deja el aviso para Iniciar sesión', () async {
    final container = buildContainer();
    watch(container, 'tok');

    final saved = await viewModel(
      container,
      'tok',
    ).save(newPassword: 'nueva-clave-1', repeated: 'nueva-clave-1');

    expect(saved, isTrue);
    expect(resets, [('tok', 'nueva-clave-1')]);
    expect(container.read(loginNoticeProvider), passwordChangedNotice);
  });

  test('distintas o muy cortas: lo marca y no llama a la API', () async {
    final container = buildContainer();
    watch(container, 'tok');
    final vm = viewModel(container, 'tok');

    expect(await vm.save(newPassword: 'corta', repeated: 'corta'), isFalse);
    expect(
      container
          .read(resetPasswordViewModelProvider('tok'))
          .errors[ResetPasswordField.newPassword],
      'Usa de 8 a 64 caracteres.',
    );

    expect(
      await vm.save(newPassword: 'nueva-clave-1', repeated: 'otra-clave-1'),
      isFalse,
    );
    final state = container.read(resetPasswordViewModelProvider('tok'));
    expect(state.errors[ResetPasswordField.newPassword], isNull);
    expect(
      state.errors[ResetPasswordField.repeated],
      'Las contraseñas no coinciden.',
    );
    expect(resets, isEmpty);
  });

  test('enlace vencido o usado: pide otro enlace', () async {
    for (final code in [ApiErrorCode.expiredToken, ApiErrorCode.invalidToken]) {
      repository.onResetPassword = (_, _) async => throw ApiError(code);
      final container = buildContainer();
      watch(container, 'tok');

      expect(
        await viewModel(
          container,
          'tok',
        ).save(newPassword: 'nueva-clave-1', repeated: 'nueva-clave-1'),
        isFalse,
      );
      expect(
        container.read(resetPasswordViewModelProvider('tok')).linkInvalid,
        isTrue,
      );
      container.dispose();
    }
  });

  test('sin token en el enlace: pide otro enlace desde el inicio', () {
    final container = buildContainer();

    expect(watch(container, null).linkInvalid, isTrue);
    expect(watch(container, '').linkInvalid, isTrue);
  });

  test('contraseña muy común: en el campo', () async {
    repository.onResetPassword = (_, _) async =>
        throw const ApiError(ApiErrorCode.passwordTooCommon);
    final container = buildContainer();
    watch(container, 'tok');

    await viewModel(
      container,
      'tok',
    ).save(newPassword: 'password123', repeated: 'password123');

    expect(
      container
          .read(resetPasswordViewModelProvider('tok'))
          .errors[ResetPasswordField.newPassword],
      'Es una contraseña muy común; elige otra.',
    );
  });

  test('sin conexión: mensaje de red y sin aviso', () async {
    repository.onResetPassword = (_, _) async =>
        throw const ApiError(ApiErrorCode.network);
    final container = buildContainer();
    watch(container, 'tok');

    await viewModel(
      container,
      'tok',
    ).save(newPassword: 'nueva-clave-1', repeated: 'nueva-clave-1');

    expect(
      container.read(resetPasswordViewModelProvider('tok')).errorMessage,
      'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
    );
    expect(container.read(loginNoticeProvider), isNull);
  });

  test('con sesión abierta, primero la cierra (D80)', () async {
    final container = buildContainer(status: SessionStatus.signedIn);

    expect(watch(container, 'tok').isClosingSession, isTrue);
    await pumpEventQueue();

    expect(session.logouts, 1);
    expect(
      container.read(resetPasswordViewModelProvider('tok')).isClosingSession,
      isFalse,
    );
  });

  test('sin sesión no cierra nada', () async {
    final container = buildContainer();

    expect(watch(container, 'tok').isClosingSession, isFalse);
    await pumpEventQueue();
    expect(session.logouts, 0);
  });

  test('mientras guarda, otro toque no envía otra vez', () async {
    final pending = Completer<void>();
    repository.onResetPassword = (token, password) {
      resets.add((token, password));
      return pending.future;
    };
    final container = buildContainer();
    watch(container, 'tok');
    final vm = viewModel(container, 'tok');

    final first = vm.save(
      newPassword: 'nueva-clave-1',
      repeated: 'nueva-clave-1',
    );
    expect(
      await vm.save(newPassword: 'nueva-clave-1', repeated: 'nueva-clave-1'),
      isFalse,
    );
    pending.complete();
    await first;
    expect(resets, hasLength(1));
  });
}
