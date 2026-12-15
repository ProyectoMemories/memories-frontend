import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/members_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const albumId = '0193a7e2-0000-7000-8000-0000000000a1';
const anaId = '0193a7e2-0000-7000-8000-0000000000c1';

Map<String, Object?> memberBody({
  String userId = anaId,
  String firstName = 'Ana',
  String username = 'ana.rios',
  String role = 'editor',
}) => {
  'user_id': userId,
  'first_name': firstName,
  'paternal_surname': 'Ríos',
  'username': username,
  'role': role,
};

void main() {
  late FakeHttpAdapter adapter;

  MembersRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return MembersRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter((_) async => jsonReply(200, memberBody())),
  );

  test('members trae la lista en el orden de la API', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'items': [
        memberBody(userId: 'v', firstName: 'Victor', role: 'owner'),
        memberBody(),
      ],
    });

    final [owner, ana] = await buildRepository().members(albumId);

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/api/v1/albums/$albumId/members');
    expect(owner.isOwner, isTrue);
    expect(ana.fullName, 'Ana Ríos');
    expect(ana.username, 'ana.rios');
    expect(ana.role, AlbumRole.editor);
  });

  test('changeRole manda el rol y devuelve el miembro', () async {
    adapter.handler = (_) async => jsonReply(200, memberBody(role: 'viewer'));

    final member = await buildRepository().changeRole(
      albumId,
      anaId,
      AlbumRole.viewer,
    );

    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.path, '/api/v1/albums/$albumId/members/$anaId');
    expect(request.data, {'role': 'viewer'});
    expect(member.role, AlbumRole.viewer);
  });

  test('changeRole pasa member_not_found', () async {
    adapter.handler = (_) async => apiError(404, 'member_not_found');
    await expectLater(
      buildRepository().changeRole(albumId, anaId, AlbumRole.viewer),
      throwsApiError(ApiErrorCode.memberNotFound),
    );
  });

  test('remove y leave llaman a sus rutas', () async {
    adapter.handler = (_) async => ResponseBody.fromString('', 204);

    await buildRepository().remove(albumId, anaId);
    await buildRepository().leave(albumId);

    final [remove, leave] = adapter.requests;
    expect(remove.method, 'DELETE');
    expect(remove.path, '/api/v1/albums/$albumId/members/$anaId');
    expect(leave.method, 'DELETE');
    expect(leave.path, '/api/v1/albums/$albumId/members/me');
  });

  test('leave pasa owner_cannot_leave y not_found', () async {
    adapter.handler = (_) async => apiError(422, 'owner_cannot_leave');
    await expectLater(
      buildRepository().leave(albumId),
      throwsApiError(ApiErrorCode.ownerCannotLeave),
    );
    adapter.handler = (_) async => apiError(404, 'not_found');
    await expectLater(
      buildRepository().leave(albumId),
      throwsApiError(ApiErrorCode.notFound),
    );
  });
}
