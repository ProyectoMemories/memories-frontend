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

part 'response422_write_description_api_v1_albums_album_id_descriptions_post.g.dart';

/// Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost
    implements
        Built<Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost,
            Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost._();

  factory Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost(
          [void updates(
              Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder
                  b)]) =
      _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<
          Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost>
      get serializer =>
          _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostSerializer();
}

class _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostSerializer
    implements
        PrimitiveSerializer<
            Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost> {
  @override
  final Iterable<Type> types = const [
    Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost,
    _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost
  ];

  @override
  final String wireName =
      r'Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder();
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
