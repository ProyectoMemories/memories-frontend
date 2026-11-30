import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/legal_repository.dart';
import 'package:memories/view_models/legal/privacy_policy_view_model.dart';

import 'legal_fakes.dart';

void main() {
  late FakeLegalRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeLegalRepository();
    container = ProviderContainer.test(
      overrides: [legalRepositoryProvider.overrideWithValue(repository)],
    );
  });

  // Se escucha después de preparar la respuesta: al escuchar ya se pide.
  void listen() => container.listen(privacyPolicyProvider, (_, _) {});

  test('carga la política vigente', () async {
    listen();
    expect(await container.read(privacyPolicyProvider.future), samplePolicy);
    expect(repository.calls, 1);
  });

  test('un error queda como AsyncError, sin reintentos solos', () async {
    repository.onPrivacyPolicy = () async =>
        throw const ApiError(ApiErrorCode.network);
    listen();

    await expectLater(
      container.read(privacyPolicyProvider.future),
      throwsA(isA<ApiError>()),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(privacyPolicyProvider).hasError, isTrue);
    expect(repository.calls, 1);
  });

  test('retry vuelve a pedirla', () async {
    repository.onPrivacyPolicy = () async =>
        throw const ApiError(ApiErrorCode.network);
    listen();
    await expectLater(
      container.read(privacyPolicyProvider.future),
      throwsA(isA<ApiError>()),
    );

    repository.onPrivacyPolicy = () async => samplePolicy;
    container.read(privacyPolicyProvider.notifier).retry();

    expect(await container.read(privacyPolicyProvider.future), samplePolicy);
    expect(repository.calls, 2);
  });
}
