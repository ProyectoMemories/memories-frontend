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

part 'response422_add_album_tag_api_v1_albums_album_id_tags_post.g.dart';

/// Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost
    implements
        Built<Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost,
            Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost._();

  factory Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost(
          [void updates(
              Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder b)]) =
      _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost>
      get serializer =>
          _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostSerializer();
}

class _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostSerializer
    implements
        PrimitiveSerializer<Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost> {
  @override
  final Iterable<Type> types = const [
    Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost,
    _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost
  ];

  @override
  final String wireName = r'Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder();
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
