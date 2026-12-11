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

part 'response422_update_album_api_v1_albums_album_id_patch.g.dart';

/// Response422UpdateAlbumApiV1AlbumsAlbumIdPatch
///
/// Properties:
/// * [code]
/// * [message]
/// * [errors]
@BuiltValue()
abstract class Response422UpdateAlbumApiV1AlbumsAlbumIdPatch
    implements
        Built<Response422UpdateAlbumApiV1AlbumsAlbumIdPatch,
            Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder> {
  /// Any Of [ErrorResponse], [ValidationErrorResponse]
  AnyOf get anyOf;

  Response422UpdateAlbumApiV1AlbumsAlbumIdPatch._();

  factory Response422UpdateAlbumApiV1AlbumsAlbumIdPatch(
          [void updates(
              Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder b)]) =
      _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(
          Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder b) =>
      b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Response422UpdateAlbumApiV1AlbumsAlbumIdPatch>
      get serializer =>
          _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatchSerializer();
}

class _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatchSerializer
    implements
        PrimitiveSerializer<Response422UpdateAlbumApiV1AlbumsAlbumIdPatch> {
  @override
  final Iterable<Type> types = const [
    Response422UpdateAlbumApiV1AlbumsAlbumIdPatch,
    _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch
  ];

  @override
  final String wireName = r'Response422UpdateAlbumApiV1AlbumsAlbumIdPatch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Response422UpdateAlbumApiV1AlbumsAlbumIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {}

  @override
  Object serialize(
    Serializers serializers,
    Response422UpdateAlbumApiV1AlbumsAlbumIdPatch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final anyOf = object.anyOf;
    return serializers.serialize(anyOf,
        specifiedType: FullType(
            AnyOf, anyOf.types.map((type) => FullType(type)).toList()))!;
  }

  @override
  Response422UpdateAlbumApiV1AlbumsAlbumIdPatch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder();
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
