import 'package:dio/dio.dart';
import 'package:memories_api/memories_api.dart';

import 'api_error.dart';

// La misma marca que pone el cliente generado en los endpoints con token:
// sin ella SessionInterceptor no agrega el token y la API responde 401.
const _bearerAuth = <String, Object>{
  'secure': [
    {'type': 'http', 'scheme': 'bearer', 'name': 'HTTPBearer'},
  ],
};

/// PATCH que puede mandar campos en `null` para borrarlos.
///
/// El cliente generado (`dart-dio`) omite los null, así que no sirve para
/// quitar un valor (design de users §8, design de albums §2). [request] es el
/// cuerpo que da el serializador generado; se le agregan [nulls] y va por el
/// mismo dio, con su interceptor de sesión. [decode] lee la respuesta con el
/// serializador generado. Hacia arriba solo sale [ApiError].
Future<R> patchWithNulls<R>(
  MemoriesApi client, {
  required String path,
  required Object? request,
  required Iterable<String> nulls,
  required R? Function(Object data) decode,
}) async {
  final body = Map<String, Object?>.of(request! as Map<String, Object?>);
  for (final field in nulls) {
    body[field] = null;
  }
  final Response<Object> response;
  try {
    response = await client.dio.patch<Object>(
      path,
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
  final R? result;
  try {
    result = decode(data);
  } catch (_) {
    // Una respuesta con otra forma es un error de la API, como en los
    // métodos generados.
    throw const ApiError(ApiErrorCode.unknown);
  }
  if (result == null) throw const ApiError(ApiErrorCode.unknown);
  return result;
}
