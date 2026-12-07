import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/session/refresh_gate.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories_api/memories_api.dart';

import 'fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late InMemoryTokenStore store;
  late RefreshGate gate;

  AuthRepository buildRepository(ClientPlatform platform) {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return AuthRepository(
      api: MemoriesApi(dio: dio).getAuthApi(),
      tokenStore: store,
      platform: platform,
      refreshGate: gate,
    );
  }

  setUp(() {
    adapter = FakeHttpAdapter((_) async => jsonReply(204));
    store = InMemoryTokenStore();
    gate = RefreshGate();
  });

  group('login', () {
    test('en Android envía la plataforma y guarda los dos tokens', () async {
      adapter.handler = (_) async =>
          jsonReply(200, tokenBody('acceso-1', 'sesion.secreto-1'));

      await buildRepository(ClientPlatform.android)
          .login(identifier: 'ana@ejemplo.pe', password: 'clave-segura');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/login');
      expect(request.data, {
        'identifier': 'ana@ejemplo.pe',
        'password': 'clave-segura',
        'platform': 'android',
      });
      expect(store.tokens?.accessToken, 'acceso-1');
      expect(store.tokens?.refreshToken, 'sesion.secreto-1');
    });

    test('en web envía platform web y guarda solo el de acceso', () async {
      adapter.handler = (_) async => jsonReply(200, tokenBody('acceso-1'));

      await buildRepository(ClientPlatform.web)
          .login(identifier: 'ana', password: 'clave-segura');

      expect((adapter.requests.single.data as Map)['platform'], 'web');
      expect(store.tokens?.accessToken, 'acceso-1');
      expect(store.tokens?.refreshToken, isNull);
    });

    test('datos incorrectos: invalidCredentials y no guarda nada', () async {
      adapter.handler = (_) async => apiError(401, 'invalid_credentials');

      await expectLater(
        buildRepository(ClientPlatform.android)
            .login(identifier: 'ana', password: 'otra-clave'),
        throwsApiError(ApiErrorCode.invalidCredentials),
      );
      expect(store.tokens, isNull);
    });

    test('cuenta sin verificar y suspendida tienen su propio código', () async {
      final repository = buildRepository(ClientPlatform.android);

      adapter.handler = (_) async => apiError(403, 'email_not_verified');
      await expectLater(
        repository.login(identifier: 'ana', password: 'clave-segura'),
        throwsApiError(ApiErrorCode.emailNotVerified),
      );

      adapter.handler = (_) async => apiError(403, 'account_suspended');
      await expectLater(
        repository.login(identifier: 'ana', password: 'clave-segura'),
        throwsApiError(ApiErrorCode.accountSuspended),
      );
    });

    test('demasiados intentos: trae los segundos de Retry-After', () async {
      adapter.handler = (_) async =>
          apiError(429, 'too_many_requests', {'retry-after': '42'});

      await expectLater(
        buildRepository(ClientPlatform.android)
            .login(identifier: 'ana', password: 'clave-segura'),
        throwsA(
          isA<ApiError>()
              .having((e) => e.code, 'code', ApiErrorCode.tooManyRequests)
              .having(
                (e) => e.retryAfter,
                'retryAfter',
                const Duration(seconds: 42),
              ),
        ),
      );
    });

    test('sin conexión o error 5xx: network', () async {
      final repository = buildRepository(ClientPlatform.android);

      adapter.handler = (request) async => throw DioException.connectionError(
        requestOptions: request,
        reason: 'sin red',
      );
      await expectLater(
        repository.login(identifier: 'ana', password: 'clave-segura'),
        throwsApiError(ApiErrorCode.network),
      );

      adapter.handler = (_) async => jsonReply(503, {'detail': 'caído'});
      await expectLater(
        repository.login(identifier: 'ana', password: 'clave-segura'),
        throwsApiError(ApiErrorCode.network),
      );
    });

    test('un code que la app no conoce: unknown', () async {
      adapter.handler = (_) async => apiError(400, 'algo_nuevo');

      await expectLater(
        buildRepository(ClientPlatform.android)
            .login(identifier: 'ana', password: 'clave-segura'),
        throwsApiError(ApiErrorCode.unknown),
      );
    });
  });

  group('refresh', () {
    test('en Android envía el token guardado y guarda el rotado', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso-1',
        refreshToken: 'sesion.secreto-1',
      );
      adapter.handler = (_) async =>
          jsonReply(200, tokenBody('acceso-2', 'sesion.secreto-2'));

      await buildRepository(ClientPlatform.android).refresh();

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/refresh');
      expect(request.data, {'refresh_token': 'sesion.secreto-1'});
      expect(store.tokens?.accessToken, 'acceso-2');
      expect(store.tokens?.refreshToken, 'sesion.secreto-2');
    });

    test('en web va sin cuerpo: el navegador manda la cookie', () async {
      adapter.handler = (_) async => jsonReply(200, tokenBody('acceso-2'));

      await buildRepository(ClientPlatform.web).refresh();

      expect(adapter.requests.single.data, isNull);
      expect(store.tokens?.accessToken, 'acceso-2');
    });

    test('en Android sin token guardado no llama a la API', () async {
      await expectLater(
        buildRepository(ClientPlatform.android).refresh(),
        throwsApiError(ApiErrorCode.invalidRefreshToken),
      );
      expect(adapter.requests, isEmpty);
    });

    test('dos renovaciones a la vez = una sola petición a la API', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso-1',
        refreshToken: 'sesion.secreto-1',
      );
      adapter.handler = (_) async =>
          jsonReply(200, tokenBody('acceso-2', 'sesion.secreto-2'));
      final repository = buildRepository(ClientPlatform.android);

      await Future.wait([repository.refresh(), repository.refresh()]);

      expect(adapter.requests, hasLength(1));
    });

    test('sesión revocada o vencida: invalidRefreshToken', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso-1',
        refreshToken: 'sesion.secreto-1',
      );
      adapter.handler = (_) async => apiError(401, 'invalid_refresh_token');

      await expectLater(
        buildRepository(ClientPlatform.android).refresh(),
        throwsApiError(ApiErrorCode.invalidRefreshToken),
      );
    });
  });

  group('registro y verificación', () {
    final registration = Registration(
      username: 'ana.lopez',
      email: 'ana@ejemplo.pe',
      password: 'clave-segura',
      firstName: 'Ana',
      paternalSurname: 'López',
      maternalSurname: null,
      birthDate: DateTime(2001, 3, 9, 23, 59),
      acceptsPrivacyPolicy: true,
    );

    test('register envía los datos con la fecha sin hora', () async {
      adapter.handler = (_) async => jsonReply(201, {
        'id': '7a1c3f1e-0000-4000-8000-000000000000',
        'username': 'ana.lopez',
        'email': 'ana@ejemplo.pe',
        'status': 'unverified',
      });

      await buildRepository(ClientPlatform.web).register(registration);

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/register');
      expect(request.data, {
        'username': 'ana.lopez',
        'email': 'ana@ejemplo.pe',
        'password': 'clave-segura',
        'first_name': 'Ana',
        'paternal_surname': 'López',
        'birth_date': '2001-03-09',
        'accepts_privacy_policy': true,
      });
      expect(store.tokens, isNull);
    });

    test('usuario o correo en uso: su propio código', () async {
      adapter.handler = (_) async => apiError(409, 'email_taken');
      await expectLater(
        buildRepository(ClientPlatform.web).register(registration),
        throwsApiError(ApiErrorCode.emailTaken),
      );
    });

    test('validation_error: dice qué campos rechazó la API', () async {
      adapter.handler = (_) async => jsonReply(422, {
        'code': 'validation_error',
        'message': 'Hay datos inválidos.',
        'errors': [
          {'field': 'email', 'message': 'value is not a valid email'},
          {'field': 'username', 'message': 'No puede tener dos puntos.'},
        ],
      });
      await expectLater(
        buildRepository(ClientPlatform.web).register(registration),
        throwsA(
          isA<ApiError>()
              .having((e) => e.code, 'code', ApiErrorCode.validationError)
              .having((e) => e.fields, 'fields', {'email', 'username'}),
        ),
      );
    });

    test('verifyEmail manda el token del enlace', () async {
      adapter.handler = (_) async => jsonReply(204);

      await buildRepository(ClientPlatform.web).verifyEmail('token-1');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/verify-email');
      expect(request.data, {'token': 'token-1'});
    });

    test('verifyEmail con el enlace vencido: expiredToken', () async {
      adapter.handler = (_) async => apiError(400, 'expired_token');
      await expectLater(
        buildRepository(ClientPlatform.web).verifyEmail('token-1'),
        throwsApiError(ApiErrorCode.expiredToken),
      );
    });

    test('resendVerification acepta el 202 sin cuerpo de la API', () async {
      adapter.handler = (_) async =>
          ResponseBody.fromString('', 202, headers: {});

      await buildRepository(ClientPlatform.web)
          .resendVerification('ana@ejemplo.pe');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/verify-email/resend');
      expect(request.data, {'email': 'ana@ejemplo.pe'});
    });
  });

  group('contraseñas', () {
    test('forgotPassword envía el correo; la API responde 202', () async {
      adapter.handler = (_) async => jsonReply(202, {'detail': 'ok'});

      await buildRepository(ClientPlatform.android)
          .forgotPassword('ana@ejemplo.pe');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/password/forgot');
      expect(request.data, {'email': 'ana@ejemplo.pe'});
    });

    test('resetPassword envía el token y la nueva', () async {
      await buildRepository(ClientPlatform.android)
          .resetPassword(token: 'tok', newPassword: 'nueva-clave-1');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/password/reset');
      expect(request.data, {'token': 'tok', 'new_password': 'nueva-clave-1'});
    });

    test('resetPassword con enlace vencido: expiredToken', () async {
      adapter.handler = (_) async => apiError(400, 'expired_token');

      await expectLater(
        buildRepository(ClientPlatform.android)
            .resetPassword(token: 'tok', newPassword: 'nueva-clave-1'),
        throwsApiError(ApiErrorCode.expiredToken),
      );
    });

    test('changePassword envía las dos y borra los tokens locales', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso',
        refreshToken: 'sesion.secreto',
      );

      await buildRepository(
        ClientPlatform.android,
      ).changePassword(currentPassword: 'actual-1', newPassword: 'nueva-1234');

      final request = adapter.requests.single;
      expect(request.path, '/api/v1/auth/password/change');
      expect(request.data, {
        'current_password': 'actual-1',
        'new_password': 'nueva-1234',
      });
      // La API revocó todas las sesiones (D73): los tokens ya no sirven.
      expect(store.tokens, isNull);
    });

    test(
      'changePassword con la actual incorrecta conserva la sesión',
      () async {
        const tokens = SessionTokens(
          accessToken: 'acceso',
          refreshToken: 'sesion.secreto',
        );
        store.tokens = tokens;
        adapter.handler = (_) async =>
            apiError(422, 'current_password_incorrect');

        await expectLater(
          buildRepository(
            ClientPlatform.android,
          ).changePassword(currentPassword: 'otra', newPassword: 'nueva-1234'),
          throwsApiError(ApiErrorCode.currentPasswordIncorrect),
        );
        expect(store.tokens?.accessToken, 'acceso');
      },
    );
  });

  group('changeUsername', () {
    test('manda PATCH /auth/username y conserva la sesión', () async {
      store = InMemoryTokenStore(const SessionTokens(accessToken: 'acceso'));

      await buildRepository(ClientPlatform.android).changeUsername('ana.rios');

      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/v1/auth/username');
      expect(request.data, {'username': 'ana.rios'});
      expect(store.tokens?.accessToken, 'acceso');
    });

    test('usuario de otra cuenta: usernameTaken', () async {
      adapter.handler = (_) async => apiError(409, 'username_taken');

      await expectLater(
        buildRepository(ClientPlatform.web).changeUsername('luis.rios'),
        throwsApiError(ApiErrorCode.usernameTaken),
      );
    });
  });

  group('deactivateAccount', () {
    test('manda la contraseña y borra los tokens locales', () async {
      store = InMemoryTokenStore(
        const SessionTokens(accessToken: 'acceso', refreshToken: 'sesion.s'),
      );

      await buildRepository(ClientPlatform.android)
          .deactivateAccount('actual-1');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/auth/account/deactivate');
      expect(request.data, {'current_password': 'actual-1'});
      expect(store.tokens, isNull);
    });

    test('contraseña incorrecta: conserva la sesión', () async {
      store = InMemoryTokenStore(const SessionTokens(accessToken: 'acceso'));
      adapter.handler = (_) async =>
          apiError(422, 'current_password_incorrect');

      await expectLater(
        buildRepository(ClientPlatform.web).deactivateAccount('otra'),
        throwsApiError(ApiErrorCode.currentPasswordIncorrect),
      );
      expect(store.tokens?.accessToken, 'acceso');
    });
  });

  group('deleteAccount', () {
    test('manda la contraseña y borra los tokens locales', () async {
      store = InMemoryTokenStore(
        const SessionTokens(accessToken: 'acceso', refreshToken: 'sesion.s'),
      );

      await buildRepository(ClientPlatform.android).deleteAccount('actual-1');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/auth/account/delete');
      expect(request.data, {'current_password': 'actual-1'});
      expect(store.tokens, isNull);
    });

    test('contraseña incorrecta: conserva la sesión', () async {
      store = InMemoryTokenStore(const SessionTokens(accessToken: 'acceso'));
      adapter.handler = (_) async =>
          apiError(422, 'current_password_incorrect');

      await expectLater(
        buildRepository(ClientPlatform.web).deleteAccount('otra'),
        throwsApiError(ApiErrorCode.currentPasswordIncorrect),
      );
      expect(store.tokens?.accessToken, 'acceso');
    });
  });

  group('logout', () {
    test(
      'en Android revoca con el token guardado y borra los locales',
      () async {
        store.tokens = const SessionTokens(
          accessToken: 'acceso-1',
          refreshToken: 'sesion.secreto-1',
        );

        await buildRepository(ClientPlatform.android).logout();

        final request = adapter.requests.single;
        expect(request.path, '/api/v1/auth/logout');
        expect(request.data, {'refresh_token': 'sesion.secreto-1'});
        expect(store.tokens, isNull);
      },
    );

    test('con una renovación en curso, espera y revoca con el token '
        'rotado', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso-1',
        refreshToken: 'sesion.secreto-1',
      );
      final refreshAnswer = Completer<void>();
      adapter.handler = (request) async {
        if (request.path.endsWith('/refresh')) {
          await refreshAnswer.future;
          return jsonReply(200, tokenBody('acceso-2', 'sesion.secreto-2'));
        }
        return jsonReply(204);
      };
      final repository = buildRepository(ClientPlatform.android);

      final renewal = repository.refresh();
      await pumpEventQueue();
      final loggingOut = repository.logout();
      await pumpEventQueue();
      refreshAnswer.complete();
      await Future.wait([renewal, loggingOut]);

      // Con el token viejo la API vería reuso; y la renovación tardía no
      // vuelve a guardar tokens después de cerrar sesión.
      expect(adapter.requests.last.path, '/api/v1/auth/logout');
      expect(adapter.requests.last.data, {'refresh_token': 'sesion.secreto-2'});
      expect(store.tokens, isNull);
    });

    test('en web va sin cuerpo', () async {
      store.tokens = const SessionTokens(accessToken: 'acceso-1');

      await buildRepository(ClientPlatform.web).logout();

      expect(adapter.requests.single.data, isNull);
      expect(store.tokens, isNull);
    });

    test('si la API falla, igual borra los tokens y avisa el error', () async {
      store.tokens = const SessionTokens(
        accessToken: 'acceso-1',
        refreshToken: 'sesion.secreto-1',
      );
      adapter.handler = (request) async => throw DioException.connectionError(
        requestOptions: request,
        reason: 'sin red',
      );

      await expectLater(
        buildRepository(ClientPlatform.android).logout(),
        throwsApiError(ApiErrorCode.network),
      );
      expect(store.tokens, isNull);
    });
  });
}

Matcher throwsApiError(ApiErrorCode code) =>
    throwsA(isA<ApiError>().having((e) => e.code, 'code', code));
