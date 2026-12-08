import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/admin_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories_api/memories_api.dart';

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

Map<String, Object?> accountBody({
  String id = '0193a7e2-0000-7000-8000-000000000001',
  String username = 'ana.paz',
  String status = 'active',
  bool isSuperuser = false,
}) => {
  'id': id,
  'username': username,
  'email': '$username@correo.com',
  'first_name': 'Ana',
  'paternal_surname': 'Paz',
  'maternal_surname': null,
  'status': status,
  'is_superuser': isSuperuser,
  'created_at': '2026-12-07T15:04:05Z',
};

void main() {
  late FakeHttpAdapter adapter;

  AdminRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return AdminRepository(api: MemoriesApi(dio: dio));
  }

  setUp(() => adapter = FakeHttpAdapter((_) async => jsonReply(204)));

  group('listAccounts', () {
    test('pide la página y traduce cada cuenta', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [
          accountBody(status: 'suspended'),
          accountBody(
            username: 'vic',
            status: 'pending_deletion',
            isSuperuser: true,
          ),
        ],
        'next_cursor': 'cursor-1',
      });

      final page = await buildRepository().listAccounts(
        search: 'an',
        cursor: 'cursor-0',
      );

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/v1/admin/accounts');
      expect(request.queryParameters, {
        'q': 'an',
        'limit': 20,
        'cursor': 'cursor-0',
      });
      expect(page.nextCursor, 'cursor-1');
      final [ana, vic] = page.items;
      expect(ana.displayName, 'Ana Paz');
      expect(ana.email, 'ana.paz@correo.com');
      expect(ana.state, AccountState.suspended);
      expect(vic.state, AccountState.pendingDeletion);
      expect(vic.isSuperuser, isTrue);
    });

    test('sin búsqueda no manda q; última página sin cursor', () async {
      adapter.handler = (_) async => jsonReply(200, {
        'items': [accountBody()],
        'next_cursor': null,
      });

      final page = await buildRepository().listAccounts(search: '');

      expect(adapter.requests.single.queryParameters, {'limit': 20});
      expect(page.nextCursor, isNull);
    });

    test('manda los filtros de estado y de superusuario', () async {
      adapter.handler = (_) async =>
          jsonReply(200, {'items': <Object>[], 'next_cursor': null});

      await buildRepository().listAccounts(
        state: AccountState.pendingDeletion,
        superuser: false,
      );

      final query = adapter.requests.single.queryParameters;
      expect(query['status'], 'pending_deletion');
      expect('${query['superuser']}', 'false');
    });

    test('quien no es superusuario: notFound', () async {
      adapter.handler = (_) async => apiError(404, 'not_found');

      await expectLater(
        buildRepository().listAccounts(),
        throwsApiError(ApiErrorCode.notFound),
      );
    });
  });

  group('suspender y levantar', () {
    test('POST a suspend y a unsuspend con el id', () async {
      final repository = buildRepository();

      await repository.suspend('id-1');
      await repository.liftSuspension('id-1');

      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'POST /api/v1/admin/accounts/id-1/suspend',
        'POST /api/v1/admin/accounts/id-1/unsuspend',
      ]);
    });

    test('traduce los 409 de la API', () async {
      adapter.handler = (_) async => apiError(409, 'cannot_suspend_superuser');
      await expectLater(
        buildRepository().suspend('id-1'),
        throwsApiError(ApiErrorCode.cannotSuspendSuperuser),
      );

      adapter.handler = (_) async => apiError(409, 'account_pending_deletion');
      await expectLater(
        buildRepository().suspend('id-1'),
        throwsApiError(ApiErrorCode.accountPendingDeletion),
      );
    });

    test('sin conexión: network', () async {
      adapter.handler = (_) async => jsonReply(503);

      await expectLater(
        buildRepository().liftSuspension('id-1'),
        throwsApiError(ApiErrorCode.network),
      );
    });
  });
}
