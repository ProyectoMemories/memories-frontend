import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/legal_repository.dart';
import 'package:memories_api/memories_api.dart';

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;

  LegalRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return LegalRepository(api: MemoriesApi(dio: dio).getLegalApi());
  }

  setUp(
    () => adapter = FakeHttpAdapter(
      (_) async =>
          jsonReply(200, {'version': '2026-11-borrador', 'text': '# Política'}),
    ),
  );

  test('pide GET /legal/privacy-policy sin token y traduce', () async {
    final policy = await buildRepository().privacyPolicy();

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/legal/privacy-policy');
    // Es pública: el interceptor no le pone token.
    expect(request.extra['secure'], anyOf(isNull, isEmpty));
    expect(policy.version, '2026-11-borrador');
    expect(policy.text, '# Política');
  });

  test('sin conexión o 5xx: ApiError de red', () async {
    adapter.handler = (_) async => jsonReply(503);

    await expectLater(
      buildRepository().privacyPolicy(),
      throwsApiError(ApiErrorCode.network),
    );
  });
}
