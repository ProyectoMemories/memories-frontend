import 'dart:convert';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'api_client.dart';
import 'api_error.dart';

/// Una imagen de la API (foto, miniatura o portada), pedida con el `dio` del
/// cliente: lleva el token y lo renueva igual que el resto (design.md §12.2).
///
/// Dos `ApiImage` con la misma [path] son la misma clave del `imageCache`:
/// una foto ya vista no se vuelve a pedir al ir y volver. Las vistas solo
/// ven un [ImageProvider], nunca `dio` (CLAUDE.md §7).
@immutable
class ApiImage extends ImageProvider<ApiImage> {
  const ApiImage(this.path, {required this._dio});

  /// Ruta en la API, por ejemplo `/api/v1/albums/…/photos/…/thumbnail`.
  final String path;
  final Dio _dio;

  @override
  Future<ApiImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ApiImage>(this);

  @override
  ImageStreamCompleter loadImage(ApiImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _load(decode),
        scale: 1,
        debugLabel: path,
      );

  // Un error de la API llega a la imagen como ApiError: `Image` lo muestra
  // con su errorBuilder y el imageCache no lo guarda.
  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final Response<List<int>> response;
    try {
      response = await _dio.get<List<int>>(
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
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    );
    return decode(buffer);
  }

  // Se pidieron bytes, así que el error de la API (`{"code": …}`) también
  // llega en bytes: se lee como JSON para no perder el código.
  static DioException _withJsonBody(DioException error) {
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

  @override
  bool operator ==(Object other) => other is ApiImage && other.path == path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'ApiImage($path)';
}
