import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart';

import 'api_client.dart';
import 'api_error.dart';

/// Único punto de la app que usa los endpoints de users (design.md §2).
///
/// El token lo pone `SessionInterceptor`: si la sesión ya no vale, él avisa y
/// la app vuelve a Iniciar sesión.
class UsersRepository {
  UsersRepository({required MemoriesApi api})
    : _client = api,
      _api = api.getUsersApi();

  static const _myProfilePath = '/api/v1/users/me';

  // La misma marca que pone el cliente generado en los endpoints con token:
  // sin ella SessionInterceptor no agrega el token y la API responde 401.
  static const _bearerAuth = <String, Object>{
    'secure': [
      {'type': 'http', 'scheme': 'bearer', 'name': 'HTTPBearer'},
    ],
  };

  final MemoriesApi _client;
  final UsersApi _api;

  /// Datos de la cuenta que inició sesión (`GET /users/me`).
  Future<Profile> myProfile() async {
    final Response<ProfileResponse> response;
    try {
      response = await _api.getMyProfileApiV1UsersMeGet();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    // Un 200 sin cuerpo no debería llegar; si llega, es un error de la API.
    final body = response.data;
    if (body == null) throw const ApiError(ApiErrorCode.unknown);
    return _toProfile(body);
  }

  /// Cambia nombres y apellidos (`PATCH /users/me`, HU-02). Solo manda lo
  /// que [changes] trae.
  ///
  /// No usa el método generado: `dart-dio` omite los campos null y así no se
  /// podría quitar el apellido materno (design.md §8). El cuerpo sale del
  /// serializador generado y va por el mismo dio, con su interceptor.
  Future<Profile> updateMyProfile(ProfileChanges changes) async {
    final request = UpdateProfileRequest(
      (b) => b
        ..firstName = changes.firstName
        ..paternalSurname = changes.paternalSurname
        ..maternalSurname = changes.maternalSurname?.value,
    );
    final body = Map<String, Object?>.of(
      _client.serializers.serializeWith(
        UpdateProfileRequest.serializer,
        request,
      ) as Map<String, Object?>,
    );
    if (changes.maternalSurname case (value: null)) {
      body['maternal_surname'] = null;
    }
    final Response<Object> response;
    try {
      response = await _client.dio.patch<Object>(
        _myProfilePath,
        data: body,
        options: Options(
          extra: _bearerAuth,
          contentType: Headers.jsonContentType,
        ),
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    final data = response.data;
    if (data == null) throw const ApiError(ApiErrorCode.unknown);
    final ProfileResponse? profile;
    try {
      profile = _client.serializers.deserializeWith(
        ProfileResponse.serializer,
        data,
      );
    } catch (_) {
      // Una respuesta con otra forma es un error de la API, como en el
      // método generado: hacia arriba solo sale ApiError.
      throw const ApiError(ApiErrorCode.unknown);
    }
    if (profile == null) throw const ApiError(ApiErrorCode.unknown);
    return _toProfile(profile);
  }

  static Profile _toProfile(ProfileResponse body) => Profile(
    firstName: body.firstName,
    paternalSurname: body.paternalSurname,
    maternalSurname: body.maternalSurname,
    username: body.username,
    email: body.email,
    isSuperuser: body.isSuperuser,
  );
}

/// Lo que cambia en "Editar perfil". Un campo null no se manda: no cambia.
/// El apellido materno va envuelto para distinguir "no cambia" (null) de
/// "quitarlo" (`(value: null)`).
class ProfileChanges {
  const ProfileChanges({
    this.firstName,
    this.paternalSurname,
    this.maternalSurname,
  });

  final String? firstName;
  final String? paternalSurname;
  final ({String? value})? maternalSurname;

  bool get isEmpty =>
      firstName == null && paternalSurname == null && maternalSurname == null;
}

/// Perfil de quien inició sesión, sin tipos del cliente generado (CLAUDE.md
/// §7).
class Profile {
  const Profile({
    required this.firstName,
    required this.paternalSurname,
    required this.maternalSurname,
    required this.username,
    required this.email,
    this.isSuperuser = false,
  });

  final String firstName;
  final String paternalSurname;
  final String? maternalSurname;
  final String username;
  final String email;

  /// Solo para mostrar "Administración" en Perfil; quien decide es la API
  /// (D91).
  final bool isSuperuser;

  /// Nombre y apellido paterno, como en el mockup ("Victor Vergara").
  String get displayName => '$firstName $paternalSurname';

  /// Iniciales del avatar ("VV").
  String get initials =>
      '${_firstLetter(firstName)}${_firstLetter(paternalSurname)}';

  // Por runas y no por unidades UTF-16, para no partir un carácter en dos.
  static String _firstLetter(String text) =>
      text.isEmpty ? '' : String.fromCharCode(text.runes.first).toUpperCase();
}

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepository(api: ref.watch(memoriesApiProvider)),
);
