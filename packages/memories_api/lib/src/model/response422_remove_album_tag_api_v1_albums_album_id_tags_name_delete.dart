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

part 'response422_remove_album_tag_api_v1_albums_album_id_tags_name_delete.g.dart';

/// Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete
    implements
        Built<Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete,
            Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete._();

  factory Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete(
          [void updates(
              Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder
                  b)]) =
      _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete>
      get serializer =>
          _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteSerializer();
}

class _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteSerializer
    implements
        PrimitiveSerializer<
            Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete> {
  @override
  final Iterable<Type> types = const [
    Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete,
    _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete
  ];

  @override
  final String wireName =
      r'Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder();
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
