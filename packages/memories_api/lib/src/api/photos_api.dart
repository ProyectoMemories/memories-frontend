//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:memories_api/src/api_util.dart';
import 'package:memories_api/src/model/arrange_photos_request.dart';
import 'package:memories_api/src/model/error_response.dart';
import 'package:memories_api/src/model/http_validation_error.dart';
import 'package:memories_api/src/model/photo_page_response.dart';
import 'package:memories_api/src/model/photo_response.dart';
import 'package:memories_api/src/model/response422_arrange_photos_api_v1_albums_album_id_photos_order_put.dart';
import 'package:memories_api/src/model/response422_update_photo_api_v1_albums_album_id_photos_photo_id_patch.dart';
import 'package:memories_api/src/model/response422_upload_photo_api_v1_albums_album_id_photos_post.dart';
import 'package:memories_api/src/model/update_photo_request.dart';

class PhotosApi {
  final Dio _dio;

  final Serializers _serializers;

  const PhotosApi(this._dio, this._serializers);

  /// Arrange Photos
  /// Guarda el orden a mano (HU-31, RN-88). Si lo guarda el dueño, el álbum pasa a &#x60;custom&#x60;; un editor solo puede si ya está en &#x60;custom&#x60;.
  ///
  /// Parameters:
  /// * [albumId]
  /// * [arrangePhotosRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> arrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut({
    required String albumId,
    required ArrangePhotosRequest arrangePhotosRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos/order'.replaceAll(
        '{' r'album_id' '}',
        encodeQueryParameter(_serializers, albumId, const FullType(String))
            .toString());
    final _options = Options(
      method: r'PUT',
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
      const _type = FullType(ArrangePhotosRequest);
      _bodyData =
          _serializers.serialize(arrangePhotosRequest, specifiedType: _type);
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

    return _response;
  }

  /// Delete Photo
  /// Borra la foto; quien la subió o el dueño (HU-19, RN-54).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [photoId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> deletePhotoApiV1AlbumsAlbumIdPhotosPhotoIdDelete({
    required String albumId,
    required String photoId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos/{photo_id}'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'photo_id' '}',
            encodeQueryParameter(_serializers, photoId, const FullType(String))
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

  /// Get Photo File
  /// La foto original (HU-18).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [photoId]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> getPhotoFileApiV1AlbumsAlbumIdPhotosPhotoIdFileGet({
    required String albumId,
    required String photoId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos/{photo_id}/file'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'photo_id' '}',
            encodeQueryParameter(_serializers, photoId, const FullType(String))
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

  /// Get Photo Thumbnail
  /// La miniatura JPEG de 480 px (HU-18, D98).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [photoId]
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
      getPhotoThumbnailApiV1AlbumsAlbumIdPhotosPhotoIdThumbnailGet({
    required String albumId,
    required String photoId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos/{photo_id}/thumbnail'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'photo_id' '}',
            encodeQueryParameter(_serializers, photoId, const FullType(String))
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

  /// List Photos
  /// En el orden del álbum (&#x60;photo_order&#x60;), de 30 en 30 (HU-18, HU-33).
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
  /// Returns a [Future] containing a [Response] with a [PhotoPageResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PhotoPageResponse>> listPhotosApiV1AlbumsAlbumIdPhotosGet({
    required String albumId,
    String? cursor,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos'.replaceAll(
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

    PhotoPageResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(PhotoPageResponse),
            ) as PhotoPageResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PhotoPageResponse>(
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

  /// Update Photo
  /// Cambia la fecha, el lugar o los dos; quien la subió o el dueño (HU-25, RN-83). Lo que no se manda no cambia.
  ///
  /// Parameters:
  /// * [albumId]
  /// * [photoId]
  /// * [updatePhotoRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PhotoResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PhotoResponse>>
      updatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch({
    required String albumId,
    required String photoId,
    required UpdatePhotoRequest updatePhotoRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos/{photo_id}'
        .replaceAll(
            '{' r'album_id' '}',
            encodeQueryParameter(_serializers, albumId, const FullType(String))
                .toString())
        .replaceAll(
            '{' r'photo_id' '}',
            encodeQueryParameter(_serializers, photoId, const FullType(String))
                .toString());
    final _options = Options(
      method: r'PATCH',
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
      const _type = FullType(UpdatePhotoRequest);
      _bodyData =
          _serializers.serialize(updatePhotoRequest, specifiedType: _type);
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

    PhotoResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(PhotoResponse),
            ) as PhotoResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PhotoResponse>(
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

  /// Upload Photo
  /// Sube una foto, con lugar si se quiere; el dueño y los editores (HU-17, HU-22, RN-05).
  ///
  /// Parameters:
  /// * [albumId]
  /// * [file] - JPEG, PNG o WebP de hasta 5 MB
  /// * [year] - Obligatorio, de 1900 al actual (RN-85)
  /// * [month] - 1 a 12; sin mes, solo el año (RN-85)
  /// * [day] - Opcional; pide el mes
  /// * [locationName] - Lugar (HU-22): los tres campos juntos o ninguno (RN-84)
  /// * [latitude] - -90 a 90
  /// * [longitude] - -180 a 180
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PhotoResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PhotoResponse>> uploadPhotoApiV1AlbumsAlbumIdPhotosPost({
    required String albumId,
    required MultipartFile file,
    required int year,
    int? month,
    int? day,
    String? locationName,
    num? latitude,
    num? longitude,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/albums/{album_id}/photos'.replaceAll(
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
      contentType: 'multipart/form-data',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = FormData.fromMap(<String, dynamic>{
        r'file': file,
        r'year': encodeFormParameter(_serializers, year, const FullType(int)),
        if (month != null)
          r'month':
              encodeFormParameter(_serializers, month, const FullType(int)),
        if (day != null)
          r'day': encodeFormParameter(_serializers, day, const FullType(int)),
        if (locationName != null)
          r'location_name': encodeFormParameter(
              _serializers, locationName, const FullType(String)),
        if (latitude != null)
          r'latitude':
              encodeFormParameter(_serializers, latitude, const FullType(num)),
        if (longitude != null)
          r'longitude':
              encodeFormParameter(_serializers, longitude, const FullType(num)),
      });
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

    PhotoResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null
          ? null
          : _serializers.deserialize(
              rawResponse,
              specifiedType: const FullType(PhotoResponse),
            ) as PhotoResponse;
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PhotoResponse>(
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
