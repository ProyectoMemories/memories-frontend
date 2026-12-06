import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/view_models/auth/forgot_password_view_model.dart';

import 'session_notifier_test.dart' show FakeAuthRepository;

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;
  late List<String> sent;

  setUp(() {
    repository = FakeAuthRepository();
    sent = [];
    repository.onForgotPassword = (email) async => sent.add(email);
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(forgotPasswordViewModelProvider, (_, _) {});
  });

  ForgotPasswordViewModel viewModel() =>
      container.read(forgotPasswordViewModelProvider.notifier);
  ForgotPasswordState state() =>
      container.read(forgotPasswordViewModelProvider);

  test('envía al correo sin espacios y avisa que se envió', () async {
    expect(await viewModel().send(' ana@ejemplo.pe '), isTrue);
    expect(sent, ['ana@ejemplo.pe']);
    expect(state().isSending, isFalse);
    expect(state().errorMessage, isNull);
  });

  test('sin correo o mal escrito: lo marca y no llama a la API', () async {
    expect(await viewModel().send(''), isFalse);
    expect(state().errors[ForgotPasswordField.email], 'Escribe tu correo.');

    expect(await viewModel().send('ana'), isFalse);
    expect(
      state().errors[ForgotPasswordField.email],
      'Escribe un correo válido.',
    );
    expect(sent, isEmpty);
  });

  test('demasiados intentos: cuántos segundos esperar', () async {
    repository.onForgotPassword = (_) async => throw const ApiError(
      ApiErrorCode.tooManyRequests,
      retryAfter: Duration(seconds: 30),
    );

    expect(await viewModel().send('ana@ejemplo.pe'), isFalse);
    expect(state().errorMessage, 'Demasiados intentos. Prueba en 30 segundos.');
  });

  test('sin conexión: el mensaje de red', () async {
    repository.onForgotPassword = (_) async =>
        throw const ApiError(ApiErrorCode.network);

    expect(await viewModel().send('ana@ejemplo.pe'), isFalse);
    expect(
      state().errorMessage,
      'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
    );
  });

  test('mientras envía, otro toque no manda otra vez', () async {
    final first = viewModel().send('ana@ejemplo.pe');
    expect(await viewModel().send('ana@ejemplo.pe'), isFalse);
    await first;
    expect(sent, hasLength(1));
  });
}
