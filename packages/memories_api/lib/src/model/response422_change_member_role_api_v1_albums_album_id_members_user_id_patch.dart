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

part 'response422_change_member_role_api_v1_albums_album_id_members_user_id_patch.g.dart';

/// Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch
    implements
        Built<Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch,
            Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch._();

  factory Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch(
          [void updates(
              Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder
                  b)]) =
      _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<
          Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch>
      get serializer =>
          _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchSerializer();
}

class _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchSerializer
    implements
        PrimitiveSerializer<
            Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch> {
  @override
  final Iterable<Type> types = const [
    Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch,
    _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch
  ];

  @override
  final String wireName =
      r'Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder();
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
