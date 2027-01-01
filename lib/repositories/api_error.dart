import 'package:dio/dio.dart';

/// Errores de la API que la app sabe manejar (design.md §6). Las vistas y los
/// ViewModels solo ven esto, nunca tipos de dio (CLAUDE.md §7).
enum ApiErrorCode {
  invalidCredentials('invalid_credentials'),
  emailNotVerified('email_not_verified'),
  accountSuspended('account_suspended'),
  tooManyRequests('too_many_requests'),
  usernameTaken('username_taken'),
  emailTaken('email_taken'),
  passwordLength('password_length'),
  passwordTooCommon('password_too_common'),
  underage('underage'),
  privacyPolicyNotAccepted('privacy_policy_not_accepted'),
  expiredToken('expired_token'),
  invalidToken('invalid_token'),
  currentPasswordIncorrect('current_password_incorrect'),
  invalidRefreshToken('invalid_refresh_token'),
  notAuthenticated('not_authenticated'),
  accessTokenExpired('access_token_expired'),
  originNotAllowed('origin_not_allowed'),
  notFound('not_found'),
  cannotSuspendSuperuser('cannot_suspend_superuser'),
  accountPendingDeletion('account_pending_deletion'),
  albumNameTaken('album_name_taken'),
  albumPermissionDenied('album_permission_denied'),

  /// La base rechazó el nombre de la etiqueta (RN-73): va al campo.
  invalidTag('invalid_tag'),

  /// El álbum ya tiene 10 etiquetas (RN-75, D95): va al campo.
  tooManyTags('too_many_tags'),

  /// Invitaciones (A3, D96): los tres primeros van al campo del correo.
  alreadyMember('already_member'),
  cannotInviteYourself('cannot_invite_yourself'),
  albumFull('album_full'),

  /// Al abrir una invitación (HU-12): cada uno con su mensaje.
  invitationNotFound('invitation_not_found'),
  invitationExpired('invitation_expired'),
  invitationForAnotherAccount('invitation_for_another_account'),

  /// Miembros (A3b): la app no los provoca (oculta esas acciones), pero los
  /// reconoce si llegan.
  ownerRoleFixed('owner_role_fixed'),
  ownerCannotLeave('owner_cannot_leave'),

  /// La persona ya no era miembro al cambiar su rol: se recarga la lista.
  memberNotFound('member_not_found'),

  /// Fotos (A4a, RN-37 a RN-39): cada uno con su motivo en la foto. El 503
  /// `storage_unavailable` llega como [network], igual que todo 5xx.
  photoTooLarge('photo_too_large'),
  unsupportedPhotoType('unsupported_photo_type'),
  invalidPhotoDate('invalid_photo_date'),

  /// Lugar de las fotos (A4b, RN-84, D99). El 503 `place_search_unavailable`
  /// llega como [network]; la pantalla de lugares tiene su propio texto.
  invalidLocation('invalid_location'),
  placeNotFound('place_not_found'),
  tooManyPlaceSearches('too_many_place_searches'),

  /// El cursor de la lista de fotos ya no sirve: se recarga desde el inicio.
  invalidCursor('invalid_cursor'),

  /// Orden de las fotos (A4e, RN-89). Alguien guardó otro orden mientras
  /// se pasaban las páginas: la lista vuelve a empezar sin error.
  photoOrderChanged('photo_order_changed'),

  /// Textos del álbum (A5, RN-36): vacío o de más de 2000. Va al campo.
  invalidDescription('invalid_description'),

  /// Alguien subió o borró fotos mientras se ordenaba: se recarga.
  photoOrderOutdated('photo_order_outdated'),

  /// La lista mandada repite fotos: no debería pasar.
  invalidPhotoOrder('invalid_photo_order'),

  /// Orden de los textos sueltos (A5b, RN-94), como el de las fotos: otro
  /// orden guardado mientras se pasaban las páginas (se vuelve a empezar),
  /// textos escritos o borrados mientras se ordenaba, o uno repetido.
  textOrderChanged('text_order_changed'),
  textOrderOutdated('text_order_outdated'),
  invalidTextOrder('invalid_text_order'),

  /// Recuerdos (M1): algo elegido ya no es del álbum o cambió (se recarga la
  /// selección).
  invalidMemory('invalid_memory'),

  /// Llegué al tope de recuerdos de mi cuenta (RN-59).
  tooManyMemories('too_many_memories'),

  /// 422 de formato: la API dice qué campos estaban mal en [ApiError.fields].
  validationError('validation_error'),

  /// Sin conexión, tiempo agotado o error 5xx: el mismo mensaje para todos.
  network(null),

  /// Un `code` que esta versión de la app todavía no conoce.
  unknown(null);

  const ApiErrorCode(this.wireName);

  /// Valor de `code` en la respuesta de la API.
  final String? wireName;

  static ApiErrorCode fromWire(Object? code) => values.firstWhere(
    (value) => value.wireName != null && value.wireName == code,
    orElse: () => unknown,
  );
}

class ApiError implements Exception {
  const ApiError(this.code, {this.retryAfter, this.fields = const {}});

  /// Traduce el error de dio al de la app.
  factory ApiError.fromDio(DioException error) {
    // El interceptor deja así el error de una renovación que falló.
    final cause = error.error;
    if (cause is ApiError) return cause;
    final response = error.response;
    final status = response?.statusCode;
    if (response == null || status == null || status >= 500) {
      return const ApiError(ApiErrorCode.network);
    }
    final body = response.data;
    final code = body is Map ? body['code'] : null;
    return ApiError(
      ApiErrorCode.fromWire(code),
      retryAfter: _parseRetryAfter(response.headers.value('retry-after')),
      fields: _parseFields(body),
    );
  }

  final ApiErrorCode code;

  /// Cuánto esperar antes de reintentar (`Retry-After`, D70, D77).
  final Duration? retryAfter;

  /// Campos que la API rechazó por formato (`validation_error`), con el
  /// nombre del JSON (`email`, `username`…). El mensaje lo pone la app.
  final Set<String> fields;

  static Set<String> _parseFields(Object? body) {
    final errors = body is Map ? body['errors'] : null;
    if (errors is! List) return const {};
    return {
      for (final error in errors)
        if (error is Map && error['field'] is String) error['field'] as String,
    };
  }

  static Duration? _parseRetryAfter(String? header) {
    final seconds = header == null ? null : int.tryParse(header);
    return seconds == null ? null : Duration(seconds: seconds);
  }

  @override
  String toString() => 'ApiError(${code.name})';
}

/// Hace un pedido del cliente generado y devuelve su cuerpo; un error de dio
/// llega como [ApiError]. Lo usan los repositorios que no hacen nada más con
/// la respuesta.
Future<T> readApi<T>(Future<Response<T>> Function() request) async {
  final Response<T> response;
  try {
    response = await request();
  } on DioException catch (error) {
    throw ApiError.fromDio(error);
  }
  // Un 200 sin cuerpo no debería llegar; si llega, es un error de la API.
  return response.data ?? (throw const ApiError(ApiErrorCode.unknown));
}
