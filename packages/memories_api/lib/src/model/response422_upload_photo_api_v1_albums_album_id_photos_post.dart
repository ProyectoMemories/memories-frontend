//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/error_response.dart';
import 'package:memories_api/src/model/validation_error_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/field_error.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:one_of/any_of.dart';

part 'response422_upload_photo_api_v1_albums_album_id_photos_post.g.dart';

/// Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost
    implements
        Built<Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost,
            Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost._();

  factory Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost(
          [void updates(
              Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder b)]) =
      _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost>
      get serializer =>
          _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostSerializer();
}

class _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostSerializer
    implements
        PrimitiveSerializer<
            Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost> {
  @override
  final Iterable<Type> types = const [
    Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost,
    _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost
  ];

  @override
  final String wireName = r'Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder();
    Object? anyOfDataSrc;
    final targetType = const FullType(AnyOf, [
      FullType(ValidationErrorResponse),
      FullType(ErrorResponse),
    ]);
    anyOfDataSrc = serialized;
    result.anyOf = serializers.deserialize(anyOfDataSrc,
        specifiedType: targetType) as AnyOf;
    return result.build();
  }
}
