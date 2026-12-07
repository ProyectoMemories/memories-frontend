import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories_api/memories_api.dart';

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

Map<String, Object?> profileBody({
  String? maternalSurname = 'Ríos',
  bool isSuperuser = false,
}) => {
  'id': '0193a7e2-0000-7000-8000-000000000001',
  'username': 'ana.paz',
  'email': 'ana@ejemplo.pe',
  'first_name': 'Ana',
  'paternal_surname': 'Paz',
  'maternal_surname': maternalSurname,
  'is_superuser': isSuperuser,
};

void main() {
  late FakeHttpAdapter adapter;

  UsersRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return UsersRepository(api: MemoriesApi(dio: dio));
  }

  setUp(() => adapter = FakeHttpAdapter((_) async => jsonReply(204)));

  group('myProfile', () {
    test('pide GET /users/me y traduce la respuesta', () async {
      adapter.handler = (_) async => jsonReply(200, profileBody());

      final profile = await buildRepository().myProfile();

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/api/v1/users/me');
      expect(profile.firstName, 'Ana');
      expect(profile.paternalSurname, 'Paz');
      expect(profile.maternalSurname, 'Ríos');
      expect(profile.username, 'ana.paz');
      expect(profile.email, 'ana@ejemplo.pe');
      expect(profile.isSuperuser, isFalse);
    });

    test('dice si es superusuario', () async {
      adapter.handler = (_) async =>
          jsonReply(200, profileBody(isSuperuser: true));

      final profile = await buildRepository().myProfile();

      expect(profile.isSuperuser, isTrue);
    });

    test('sin apellido materno queda null', () async {
      adapter.handler = (_) async =>
          jsonReply(200, profileBody(maternalSurname: null));

      final profile = await buildRepository().myProfile();

      expect(profile.maternalSurname, isNull);
    });

    test('sin conexión o 5xx: ApiError de red', () async {
      adapter.handler = (_) async => jsonReply(503);

      await expectLater(
        buildRepository().myProfile(),
        throwsApiError(ApiErrorCode.network),
      );
    });

    test('sesión no válida: notAuthenticated', () async {
      adapter.handler = (_) async => apiError(401, 'not_authenticated');

      await expectLater(
        buildRepository().myProfile(),
        throwsApiError(ApiErrorCode.notAuthenticated),
      );
    });
  });

  group('updateMyProfile', () {
    setUp(() => adapter.handler = (_) async => jsonReply(200, profileBody()));

    test('manda PATCH /users/me solo con lo que cambió', () async {
      final profile = await buildRepository().updateMyProfile(
        const ProfileChanges(firstName: 'Anita'),
      );

      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.path, '/api/v1/users/me');
      expect(request.data, {'first_name': 'Anita'});
      expect(profile.username, 'ana.paz');
    });

    test('va marcado como endpoint con token, igual que el generado', () async {
      await buildRepository().updateMyProfile(
        const ProfileChanges(firstName: 'Anita'),
      );
      await buildRepository().myProfile();

      final [patch, get] = adapter.requests;
      expect(patch.extra['secure'], get.extra['secure']);
      expect(patch.extra['secure'], isNotEmpty);
    });

    test('una respuesta con otra forma es ApiError, no otro error', () async {
      adapter.handler = (_) async => jsonReply(200, {'inesperado': true});

      await expectLater(
        buildRepository().updateMyProfile(
          const ProfileChanges(firstName: 'Anita'),
        ),
        throwsApiError(ApiErrorCode.unknown),
      );
    });

    test('con un apellido materno nuevo lo manda', () async {
      await buildRepository().updateMyProfile(
        const ProfileChanges(
          paternalSurname: 'Paz',
          maternalSurname: (value: 'Soto'),
        ),
      );

      expect(adapter.requests.single.data, {
        'paternal_surname': 'Paz',
        'maternal_surname': 'Soto',
      });
    });

    test('para quitar el apellido materno manda null', () async {
      adapter.handler = (_) async =>
          jsonReply(200, profileBody(maternalSurname: null));

      final profile = await buildRepository().updateMyProfile(
        const ProfileChanges(maternalSurname: (value: null)),
      );

      final data = adapter.requests.single.data as Map;
      expect(data, {'maternal_surname': null});
      expect(data.containsKey('maternal_surname'), isTrue);
      expect(profile.maternalSurname, isNull);
    });

    test('422 de la API: validationError con el campo', () async {
      adapter.handler = (_) async => jsonReply(422, {
        'code': 'validation_error',
        'message': 'Revisa los datos.',
        'errors': [
          {'field': 'first_name', 'message': 'No puede quedar vacío.'},
        ],
      });

      await expectLater(
        buildRepository().updateMyProfile(const ProfileChanges(firstName: 'x')),
        throwsA(
          isA<ApiError>()
              .having((e) => e.code, 'code', ApiErrorCode.validationError)
              .having((e) => e.fields, 'fields', {'first_name'}),
        ),
      );
    });

    test('sin conexión o 5xx: ApiError de red', () async {
      adapter.handler = (_) async => jsonReply(503);

      await expectLater(
        buildRepository().updateMyProfile(const ProfileChanges(firstName: 'x')),
        throwsApiError(ApiErrorCode.network),
      );
    });
  });

  group('Profile', () {
    const ana = Profile(
      firstName: 'Ana',
      paternalSurname: 'Paz',
      maternalSurname: 'Ríos',
      username: 'ana.paz',
      email: 'ana@ejemplo.pe',
    );

    test('displayName es nombre y apellido paterno', () {
      expect(ana.displayName, 'Ana Paz');
    });

    test('initials son la primera letra de cada uno, en mayúsculas', () {
      expect(ana.initials, 'AP');
      const angela = Profile(
        firstName: 'ángela',
        paternalSurname: 'órdenes',
        maternalSurname: null,
        username: 'angela',
        email: 'angela@ejemplo.pe',
      );
      expect(angela.initials, 'ÁÓ');
    });
  });
}
