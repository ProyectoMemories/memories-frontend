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

part 'response422_update_photo_api_v1_albums_album_id_photos_photo_id_patch.g.dart';

/// Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch
    implements
        Built<Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch,
            Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch._();

  factory Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch(
          [void updates(
              Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder
                  b)]) =
      _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch>
      get serializer =>
          _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchSerializer();
}

class _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchSerializer
    implements
        PrimitiveSerializer<
            Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch> {
  @override
  final Iterable<Type> types = const [
    Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch,
    _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch
  ];

  @override
  final String wireName =
      r'Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder();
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
