import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'album.dart';
import 'api_client.dart';
import 'api_error.dart';
import 'invitation.dart';

export 'invitation.dart';

/// Único punto de la app que usa los endpoints de invitaciones (design.md
/// §10.1). El token va en el cuerpo, nunca en la ruta.
class InvitationsRepository {
  InvitationsRepository({required api.MemoriesApi client})
    : _api = client.getAlbumsApi();

  final api.AlbumsApi _api;

  /// Invita a un correo (HU-10). Si ya tenía una pendiente, la API la anula
  /// y devuelve la nueva (RN-77).
  Future<Invitation> invite(
    String albumId,
    String email,
    AlbumRole role,
  ) async {
    final body = await _call(
      () => _api.inviteMemberApiV1AlbumsAlbumIdInvitationsPost(
        albumId: albumId,
        inviteRequest: api.InviteRequest(
          (b) => b
            ..email = email
            ..role = api.InviteRequestRoleEnum.valueOf(role.name),
        ),
      ),
    );
    return _toInvitation(body);
  }

  /// Pendientes, de la más nueva a la más antigua (HU-11).
  Future<List<Invitation>> pending(String albumId) async {
    final body = await _call(
      () => _api.listInvitationsApiV1AlbumsAlbumIdInvitationsGet(
        albumId: albumId,
      ),
    );
    return [for (final item in body.items) _toInvitation(item)];
  }

  /// Anula una pendiente. Si ya no lo estaba, la API responde igual.
  Future<void> revoke(String albumId, String invitationId) async {
    try {
      await _api
          .revokeInvitationApiV1AlbumsAlbumIdInvitationsInvitationIdDelete(
            albumId: albumId,
            invitationId: invitationId,
          );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  Future<InvitationPreview> preview(String token) async {
    final body = await _call(
      () => _api.previewInvitationApiV1AlbumsInvitationsPreviewPost(
        invitationTokenRequest: _token(token),
      ),
    );
    final inviter = body.invitedBy;
    return InvitationPreview(
      albumId: body.albumId,
      albumName: body.albumName,
      role: _role(body.role),
      invitedBy: inviter == null
          ? null
          : Inviter(
              firstName: inviter.firstName,
              paternalSurname: inviter.paternalSurname,
              username: inviter.username,
            ),
      expiresAt: body.expiresAt,
    );
  }

  Future<JoinedAlbum> accept(String token) async {
    final body = await _call(
      () => _api.acceptInvitationApiV1AlbumsInvitationsAcceptPost(
        invitationTokenRequest: _token(token),
      ),
    );
    return JoinedAlbum(albumId: body.albumId, role: _role(body.role));
  }

  static api.InvitationTokenRequest _token(String token) =>
      api.InvitationTokenRequest((b) => b..token = token);

  static Invitation _toInvitation(api.InvitationResponse body) => Invitation(
    id: body.id,
    email: body.email,
    role: _role(body.role),
    expiresAt: body.expiresAt,
  );

  // Un rol que esta versión de la app no conoce es un error de la API.
  static AlbumRole _role(api.AlbumRole role) =>
      AlbumRole.values.where((value) => value.name == role.name).firstOrNull ??
      (throw const ApiError(ApiErrorCode.unknown));

  static Future<T> _call<T>(Future<Response<T>> Function() request) async {
    final Response<T> response;
    try {
      response = await request();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    return response.data ?? (throw const ApiError(ApiErrorCode.unknown));
  }
}

final invitationsRepositoryProvider = Provider<InvitationsRepository>(
  (ref) => InvitationsRepository(client: ref.watch(memoriesApiProvider)),
);
