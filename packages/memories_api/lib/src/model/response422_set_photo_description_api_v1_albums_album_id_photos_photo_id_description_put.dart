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

part 'response422_set_photo_description_api_v1_albums_album_id_photos_photo_id_description_put.g.dart';

/// Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
    implements
        Built<
            Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut,
            Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut._();

  factory Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut(
          [void updates(
              Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder
                  b)]) =
      _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<
          Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut>
      get serializer =>
          _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutSerializer();
}

class _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutSerializer
    implements
        PrimitiveSerializer<
            Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut> {
  @override
  final Iterable<Type> types = const [
    Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut,
    _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
  ];

  @override
  final String wireName =
      r'Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
        object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
        object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
      deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder();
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
