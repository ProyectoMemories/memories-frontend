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

part 'response422_invite_member_api_v1_albums_album_id_invitations_post.g.dart';

/// Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost
    implements
        Built<Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost,
            Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost._();

  factory Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost(
      [void updates(
          Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder
              b)]) = _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost>
      get serializer =>
          _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostSerializer();
}

class _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostSerializer
    implements
        PrimitiveSerializer<
            Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost> {
  @override
  final Iterable<Type> types = const [
    Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost,
    _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost
  ];

  @override
  final String wireName =
      r'Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder();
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
