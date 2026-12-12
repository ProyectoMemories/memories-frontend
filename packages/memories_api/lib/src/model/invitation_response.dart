//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/album_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_response.g.dart';

/// Una invitación pendiente; solo la ve el dueño (RN-78).
///
/// Properties:
/// * [id]
/// * [email]
/// * [role] - editor o viewer.
/// * [createdAt]
/// * [expiresAt] - 24 h después de crearla (RN-28).
@BuiltValue()
abstract class InvitationResponse
    implements Built<InvitationResponse, InvitationResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'email')
  String get email;

  /// editor o viewer.
  @BuiltValueField(wireName: r'role')
  AlbumRole get role;
  // enum roleEnum {  owner,  editor,  viewer,  };

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  /// 24 h después de crearla (RN-28).
  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  InvitationResponse._();

  factory InvitationResponse([void updates(InvitationResponseBuilder b)]) =
      _$InvitationResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationResponse> get serializer =>
      _$InvitationResponseSerializer();
}

class _$InvitationResponseSerializer
    implements PrimitiveSerializer<InvitationResponse> {
  @override
  final Iterable<Type> types = const [InvitationResponse, _$InvitationResponse];

  @override
  final String wireName = r'InvitationResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AlbumRole),
    );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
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
    InvitationResponse object, {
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
    required InvitationResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumRole),
          ) as AlbumRole;
          result.role = valueDes;
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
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
  InvitationResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationResponseBuilder();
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
