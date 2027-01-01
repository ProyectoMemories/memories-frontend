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

part 'response422_arrange_texts_api_v1_albums_album_id_descriptions_order_put.g.dart';

/// Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut
    implements
        Built<Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut,
            Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut._();

  factory Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut(
          [void updates(
              Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder
                  b)]) =
      _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<
          Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut>
      get serializer =>
          _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutSerializer();
}

class _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutSerializer
    implements
        PrimitiveSerializer<
            Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut> {
  @override
  final Iterable<Type> types = const [
    Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut,
    _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut
  ];

  @override
  final String wireName =
      r'Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder();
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
