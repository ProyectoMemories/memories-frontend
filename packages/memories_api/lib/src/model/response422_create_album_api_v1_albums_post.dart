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

part 'response422_create_album_api_v1_albums_post.g.dart';

/// Response422CreateAlbumApiV1AlbumsPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422CreateAlbumApiV1AlbumsPost
    implements
        Built<Response422CreateAlbumApiV1AlbumsPost,
            Response422CreateAlbumApiV1AlbumsPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422CreateAlbumApiV1AlbumsPost._();

  factory Response422CreateAlbumApiV1AlbumsPost(
          [void updates(Response422CreateAlbumApiV1AlbumsPostBuilder b)]) =
      _$Response422CreateAlbumApiV1AlbumsPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(Response422CreateAlbumApiV1AlbumsPostBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422CreateAlbumApiV1AlbumsPost> get serializer =>
      _$Response422CreateAlbumApiV1AlbumsPostSerializer();
}

class _$Response422CreateAlbumApiV1AlbumsPostSerializer
    implements PrimitiveSerializer<Response422CreateAlbumApiV1AlbumsPost> {
  @override
  final Iterable<Type> types = const [
    Response422CreateAlbumApiV1AlbumsPost,
    _$Response422CreateAlbumApiV1AlbumsPost
  ];

  @override
  final String wireName = r'Response422CreateAlbumApiV1AlbumsPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422CreateAlbumApiV1AlbumsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422CreateAlbumApiV1AlbumsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422CreateAlbumApiV1AlbumsPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Response422CreateAlbumApiV1AlbumsPostBuilder();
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
