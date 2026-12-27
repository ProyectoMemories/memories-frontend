import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_error.dart';

/// Un archivo de la API: sus bytes y el tipo que dice la cabecera
/// `content-type` (por ejemplo `image/png`), si vino.
typedef ApiFile = ({Uint8List bytes, String? contentType});

/// Pide un archivo de la API (foto, miniatura o portada) con el `dio` del
/// cliente: lleva el token y lo renueva igual que el resto (design.md §12.2).
/// Lo usan `ApiImage` y la descarga de fotos (§17.1).
///
/// Un error de la API llega como [ApiError], con su código.
Future<ApiFile> getApiBytes(Dio dio, String path) async {
  final Response<List<int>> response;
  try {
    response = await dio.get<List<int>>(
      path,
      options: Options(
        responseType: ResponseType.bytes,
        extra: bearerAuthExtra,
      ),
    );
  } on DioException catch (error) {
    throw ApiError.fromDio(_withJsonBody(error));
  }
  final bytes = response.data;
  if (bytes == null || bytes.isEmpty) {
    throw const ApiError(ApiErrorCode.unknown);
  }
  return (
    bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    contentType: response.headers.value(Headers.contentTypeHeader),
  );
}

// Se pidieron bytes, así que el error de la API (`{"code": …}`) también
// llega en bytes: se lee como JSON para no perder el código.
DioException _withJsonBody(DioException error) {
  final response = error.response;
  final data = response?.data;
  if (response == null || data is! List<int>) return error;
  try {
    response.data = jsonDecode(utf8.decode(data));
  } on FormatException {
    // No era JSON: queda solo el código HTTP.
  }
  return error;
}
