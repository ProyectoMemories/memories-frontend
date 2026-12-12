//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/inviter_response.dart';
import 'package:memories_api/src/model/album_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_preview_response.g.dart';

/// InvitationPreviewResponse
///
/// Properties:
/// * [albumId]
/// * [albumName]
/// * [role]
/// * [invitedBy] - null si esa cuenta ya no existe.
/// * [expiresAt]
@BuiltValue()
abstract class InvitationPreviewResponse
    implements
        Built<InvitationPreviewResponse, InvitationPreviewResponseBuilder> {
  @BuiltValueField(wireName: r'album_id')
  String get albumId;

  @BuiltValueField(wireName: r'album_name')
  String get albumName;

  @BuiltValueField(wireName: r'role')
  AlbumRole get role;
  // enum roleEnum {  owner,  editor,  viewer,  };

  /// null si esa cuenta ya no existe.
  @BuiltValueField(wireName: r'invited_by')
  InviterResponse? get invitedBy;

  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  InvitationPreviewResponse._();

  factory InvitationPreviewResponse(
          [void updates(InvitationPreviewResponseBuilder b)]) =
      _$InvitationPreviewResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationPreviewResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationPreviewResponse> get serializer =>
      _$InvitationPreviewResponseSerializer();
}

class _$InvitationPreviewResponseSerializer
    implements PrimitiveSerializer<InvitationPreviewResponse> {
  @override
  final Iterable<Type> types = const [
    InvitationPreviewResponse,
    _$InvitationPreviewResponse
  ];

  @override
  final String wireName = r'InvitationPreviewResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationPreviewResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'album_id';
    yield serializers.serialize(
      object.albumId,
      specifiedType: const FullType(String),
    );
    yield r'album_name';
    yield serializers.serialize(
      object.albumName,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AlbumRole),
    );
    yield r'invited_by';
    yield object.invitedBy == null
        ? null
        : serializers.serialize(
            object.invitedBy,
            specifiedType: const FullType.nullable(InviterResponse),
          );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationPreviewResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object,
            specifiedType: specifiedType)
        .toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InvitationPreviewResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'album_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.albumId = valueDes;
          break;
        case r'album_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.albumName = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumRole),
          ) as AlbumRole;
          result.role = valueDes;
          break;
        case r'invited_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(InviterResponse),
          ) as InviterResponse?;
          if (valueDes == null) continue;
          result.invitedBy.replace(valueDes);
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationPreviewResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationPreviewResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}
