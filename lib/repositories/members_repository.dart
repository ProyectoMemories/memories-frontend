import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart' as api;

import 'album.dart';
import 'album_member.dart';
import 'api_client.dart';
import 'api_error.dart';

export 'album_member.dart';

/// Único punto de la app que usa los endpoints de miembros (design.md
/// §11.1). Un álbum ajeno o del que ya salí llega como 404 (D60).
class MembersRepository {
  MembersRepository({required api.MemoriesApi client})
    : _api = client.getAlbumsApi();

  final api.AlbumsApi _api;

  /// El dueño primero y después los miembros por nombre (HU-13).
  Future<List<AlbumMember>> members(String albumId) async {
    final body = await _call(
      () => _api.listMembersApiV1AlbumsAlbumIdMembersGet(albumId: albumId),
    );
    return [for (final item in body.items) _toMember(item)];
  }

  /// Cambia entre editor y lector; solo el dueño (HU-14, RN-69).
  Future<AlbumMember> changeRole(
    String albumId,
    String userId,
    AlbumRole role,
  ) async {
    final body = await _call(
      () => _api.changeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch(
        albumId: albumId,
        userId: userId,
        memberRoleRequest: api.MemberRoleRequest(
          (b) => b..role = api.MemberRoleRequestRoleEnum.valueOf(role.name),
        ),
      ),
    );
    return _toMember(body);
  }

  /// Saca a un miembro (HU-15). Si ya no estaba, la API responde igual.
  Future<void> remove(String albumId, String userId) => _send(
    () => _api.removeMemberApiV1AlbumsAlbumIdMembersUserIdDelete(
      albumId: albumId,
      userId: userId,
    ),
  );

  /// Sale del álbum un editor o lector (HU-16, RN-70).
  Future<void> leave(String albumId) => _send(
    () => _api.leaveAlbumApiV1AlbumsAlbumIdMembersMeDelete(albumId: albumId),
  );

  static AlbumMember _toMember(api.MemberResponse body) => AlbumMember(
    userId: body.userId,
    firstName: body.firstName,
    paternalSurname: body.paternalSurname,
    username: body.username,
    role:
        AlbumRole.values
            .where((value) => value.name == body.role.name)
            .firstOrNull ??
        (throw const ApiError(ApiErrorCode.unknown)),
  );

  static Future<void> _send(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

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

final membersRepositoryProvider = Provider<MembersRepository>(
  (ref) => MembersRepository(client: ref.watch(memoriesApiProvider)),
);
