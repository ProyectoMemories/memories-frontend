import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/invitations_repository.dart';
import 'package:memories_api/memories_api.dart' show MemoriesApi;

import 'auth_repository_test.dart' show throwsApiError;
import 'fake_http_adapter.dart';

const albumId = '0193a7e2-0000-7000-8000-0000000000a1';
const invitationId = '0193a7e2-0000-7000-8000-0000000000b1';

Map<String, Object?> invitationBody({
  String email = 'ana@correo.com',
  String role = 'editor',
}) => {
  'id': invitationId,
  'email': email,
  'role': role,
  'created_at': '2026-12-11T10:00:00Z',
  'expires_at': '2026-12-12T10:00:00Z',
};

void main() {
  late FakeHttpAdapter adapter;

  InvitationsRepository buildRepository() {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    return InvitationsRepository(client: MemoriesApi(dio: dio));
  }

  setUp(
    () => adapter = FakeHttpAdapter(
      (_) async => jsonReply(201, invitationBody()),
    ),
  );

  test('invite manda el correo y el rol y traduce la respuesta', () async {
    final invitation = await buildRepository().invite(
      albumId,
      'ana@correo.com',
      AlbumRole.viewer,
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/albums/$albumId/invitations');
    expect(request.data, {'email': 'ana@correo.com', 'role': 'viewer'});
    expect(invitation.id, invitationId);
    expect(invitation.role, AlbumRole.editor);
    expect(invitation.expiresAt, DateTime.utc(2026, 12, 12, 10));
  });

  test('invite pasa los errores del campo', () async {
    adapter.handler = (_) async => apiError(409, 'already_member');
    await expectLater(
      buildRepository().invite(albumId, 'a@b.pe', AlbumRole.editor),
      throwsApiError(ApiErrorCode.alreadyMember),
    );
    adapter.handler = (_) async => apiError(422, 'album_full');
    await expectLater(
      buildRepository().invite(albumId, 'a@b.pe', AlbumRole.editor),
      throwsApiError(ApiErrorCode.albumFull),
    );
  });

  test('pending trae la lista', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'items': [invitationBody(), invitationBody(email: 'luis@correo.com')],
    });

    final list = await buildRepository().pending(albumId);

    expect(adapter.requests.single.method, 'GET');
    expect(
      [for (final item in list) item.email],
      ['ana@correo.com', 'luis@correo.com'],
    );
  });

  test('revoke borra la invitación de ese álbum', () async {
    adapter.handler = (_) async => ResponseBody.fromString('', 204);

    await buildRepository().revoke(albumId, invitationId);

    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/api/v1/albums/$albumId/invitations/$invitationId');
  });

  test('preview manda el token en el cuerpo', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'album_id': albumId,
      'album_name': 'Viaje a Cusco',
      'role': 'viewer',
      'invited_by': {
        'first_name': 'Victor',
        'paternal_surname': 'Vergara',
        'username': 'victor',
      },
      'expires_at': '2026-12-12T10:00:00Z',
    });

    final preview = await buildRepository().preview('secreto');

    final request = adapter.requests.single;
    expect(request.path, '/api/v1/albums/invitations/preview');
    expect(request.data, {'token': 'secreto'});
    expect(preview.albumName, 'Viaje a Cusco');
    expect(preview.role, AlbumRole.viewer);
    expect(preview.invitedBy?.fullName, 'Victor Vergara');
  });

  test('preview sin quien invita y cada error del enlace', () async {
    adapter.handler = (_) async => jsonReply(200, {
      'album_id': albumId,
      'album_name': 'Viaje',
      'role': 'editor',
      'invited_by': null,
      'expires_at': '2026-12-12T10:00:00Z',
    });
    expect((await buildRepository().preview('t')).invitedBy, isNull);

    for (final (status, code, expected) in [
      (404, 'invitation_not_found', ApiErrorCode.invitationNotFound),
      (400, 'invitation_expired', ApiErrorCode.invitationExpired),
      (
        403,
        'invitation_for_another_account',
        ApiErrorCode.invitationForAnotherAccount,
      ),
    ]) {
      adapter.handler = (_) async => apiError(status, code);
      await expectLater(
        buildRepository().preview('t'),
        throwsApiError(expected),
      );
    }
  });

  test('accept devuelve el álbum y el rol', () async {
    adapter.handler = (_) async =>
        jsonReply(200, {'album_id': albumId, 'role': 'editor'});

    final joined = await buildRepository().accept('secreto');

    final request = adapter.requests.single;
    expect(request.path, '/api/v1/albums/invitations/accept');
    expect(request.data, {'token': 'secreto'});
    expect((joined.albumId, joined.role), (albumId, AlbumRole.editor));
  });
}
