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

part 'response422_arrange_photos_api_v1_albums_album_id_photos_order_put.g.dart';

/// Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut
    implements
        Built<Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut,
            Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut._();

  factory Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut(
      [void updates(
          Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder
              b)]) = _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut>
      get serializer =>
          _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutSerializer();
}

class _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutSerializer
    implements
        PrimitiveSerializer<
            Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut> {
  @override
  final Iterable<Type> types = const [
    Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut,
    _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut
  ];

  @override
  final String wireName =
      r'Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder();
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
