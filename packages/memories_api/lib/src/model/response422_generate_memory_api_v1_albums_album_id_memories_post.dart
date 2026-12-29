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

part 'response422_generate_memory_api_v1_albums_album_id_memories_post.g.dart';

/// Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost
    implements
        Built<Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost,
            Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost._();

  factory Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost(
      [void updates(
          Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder
              b)]) = _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost>
      get serializer =>
          _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostSerializer();
}

class _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostSerializer
    implements
        PrimitiveSerializer<
            Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost> {
  @override
  final Iterable<Type> types = const [
    Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost,
    _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost
  ];

  @override
  final String wireName =
      r'Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder();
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
