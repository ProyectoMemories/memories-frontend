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

part 'response422_change_description_api_v1_albums_album_id_descriptions_description_id_patch.g.dart';

/// Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
    implements
        Built<
            Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch,
            Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch._();

  factory Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch(
          [void updates(
              Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder
                  b)]) =
      _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder
              b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<
          Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch>
      get serializer =>
          _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchSerializer();
}

class _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchSerializer
    implements
        PrimitiveSerializer<
            Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch> {
  @override
  final Iterable<Type> types = const [
    Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch,
    _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
  ];

  @override
  final String wireName =
      r'Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
        object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
        object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
      deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result =
        Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder();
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
