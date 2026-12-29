//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:memories_api/src/api_util.dart';
import 'package:memories_api/src/model/error_response.dart';
import 'package:memories_api/src/model/generate_memory_request.dart';
import 'package:memories_api/src/model/http_validation_error.dart';
import 'package:memories_api/src/model/memory_page_response.dart';
import 'package:memories_api/src/model/memory_response.dart';
import 'package:memories_api/src/model/response422_generate_memory_api_v1_albums_album_id_memories_post.dart';

class MemoriesApi {
  final Dio _dio;

  final Serializers _serializers;

  const MemoriesApi(this._dio, this._serializers);

  /// Delete Memory
  /// Borra el recuerdo con sus páginas; el dueño, o el editor que lo generó (HU-06, RN-33). No hay forma de editarlo (RN-58).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [memoryId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> deleteMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdDelete({
    required String albumId,
    required String memoryId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/memories/{memory_id}'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'memory_id' '}',
            encodeQueryParameter(_serializers, memoryId, const FullType(String))
                .toString());
    final _options = Options(
      method: r'DELETE',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

  /// Generate Memory
  /// Genera un recuerdo; el dueño y los editores (HU-01, HU-02, RN-33). Responde enseguida con status generating: las páginas se arman después (P1). La app consulta GET …/{memory_id} hasta que esté listo.
  ///
  /// Parameters:
  /// * [albumId]
  /// * [generateMemoryRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MemoryResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MemoryResponse>>
      generateMemoryApiV1AlbumsAlbumIdMemoriesPost({
    required String albumId,
    required GenerateMemoryRequest generateMemoryRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/memories'.replaceAll(
        '{' r'album_id' '}',
        encodeQueryParameter(_serializers, albumId, const FullType(String))
            .toString());
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(GenerateMemoryRequest);
      _bodyData =
          _serializers.serialize(generateMemoryRequest, specifiedType: _type);
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MemoryResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(MemoryResponse),
            ) as MemoryResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MemoryResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Get Memory
  /// Un recuerdo (HU-05).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [memoryId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MemoryResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MemoryResponse>>
      getMemoryApiV1AlbumsAlbumIdMemoriesMemoryIdGet({
    required String albumId,
    required String memoryId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/memories/{memory_id}'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'memory_id' '}',
            encodeQueryParameter(_serializers, memoryId, const FullType(String))
                .toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MemoryResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(MemoryResponse),
            ) as MemoryResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MemoryResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Get Memory Page File
  /// Una página en JPEG de 1440 × 1800 (HU-05).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [memoryId]
  /// * [position] - 1 es la primera página.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>>
      getMemoryPageFileApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionFileGet({
    required String albumId,
    required String memoryId,
    required int position,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path =
        r'/api/v1/albums/{album_id}/memories/{memory_id}/pages/{position}/file'
            .replaceAll(
                '{' r'album_id' '}',
                encodeQueryParameter(
                        _serializers, albumId, const FullType(String))
                    .toString())
            .replaceAll(
                '{' r'memory_id' '}',
                encodeQueryParameter(
                        _serializers, memoryId, const FullType(String))
                    .toString())
            .replaceAll(
                '{' r'position' '}',
                encodeQueryParameter(
                        _serializers, position, const FullType(int))
                    .toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

  /// Get Memory Page Thumbnail
  /// La misma página a 480 px de ancho, para la lista (HU-05).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [memoryId]
  /// * [position] - 1 es la primera página.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>>
      getMemoryPageThumbnailApiV1AlbumsAlbumIdMemoriesMemoryIdPagesPositionThumbnailGet({
    required String albumId,
    required String memoryId,
    required int position,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path =
        r'/api/v1/albums/{album_id}/memories/{memory_id}/pages/{position}/thumbnail'
            .replaceAll(
                '{' r'album_id' '}',
                encodeQueryParameter(
                        _serializers, albumId, const FullType(String))
                    .toString())
            .replaceAll(
                '{' r'memory_id' '}',
                encodeQueryParameter(
                        _serializers, memoryId, const FullType(String))
                    .toString())
            .replaceAll(
                '{' r'position' '}',
                encodeQueryParameter(
                        _serializers, position, const FullType(int))
                    .toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

  /// List Memories
  /// Los recuerdos, del más reciente al más antiguo, de 30 en 30 (HU-04). Los ven todos los miembros (RN-60).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [cursor] - next_cursor de la página anterior.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MemoryPageResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MemoryPageResponse>>
      listMemoriesApiV1AlbumsAlbumIdMemoriesGet({
    required String albumId,
    String? cursor,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/memories'.replaceAll(
        '{' r'album_id' '}',
        encodeQueryParameter(_serializers, albumId, const FullType(String))
            .toString());
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'HTTPBearer',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (cursor != null)
        r'cursor':
            encodeQueryParameter(_serializers, cursor, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MemoryPageResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(MemoryPageResponse),
            ) as MemoryPageResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MemoryPageResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }
}
