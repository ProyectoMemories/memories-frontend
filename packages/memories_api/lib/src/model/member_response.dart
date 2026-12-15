//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/album_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_response.g.dart';

/// MemberResponse
///
/// Properties:
/// * [userId]
/// * [firstName]
/// * [paternalSurname]
/// * [username]
/// * [role] - owner, editor o viewer (RN-03).
@BuiltValue()
abstract class MemberResponse
    implements Built<MemberResponse, MemberResponseBuilder> {
  @BuiltValueField(wireName: r'user_id')
  String get userId;

  @BuiltValueField(wireName: r'first_name')
  String get firstName;

  @BuiltValueField(wireName: r'paternal_surname')
  String get paternalSurname;

  @BuiltValueField(wireName: r'username')
  String get username;

  /// owner, editor o viewer (RN-03).
  @BuiltValueField(wireName: r'role')
  AlbumRole get role;
  // enum roleEnum {  owner,  editor,  viewer,  };

  MemberResponse._();

  factory MemberResponse([void updates(MemberResponseBuilder b)]) =
      _$MemberResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberResponse> get serializer =>
      _$MemberResponseSerializer();
}

class _$MemberResponseSerializer
    implements PrimitiveSerializer<MemberResponse> {
  @override
  final Iterable<Type> types = const [MemberResponse, _$MemberResponse];

  @override
  final String wireName = r'MemberResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(String),
    );
    yield r'first_name';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'paternal_surname';
    yield serializers.serialize(
      object.paternalSurname,
      specifiedType: const FullType(String),
    );
    yield r'username';
    yield serializers.serialize(
      object.username,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AlbumRole),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberResponse object, {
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
    required MemberResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.userId = valueDes;
          break;
        case r'first_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'paternal_surname':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.paternalSurname = valueDes;
          break;
        case r'username':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.username = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumRole),
          ) as AlbumRole;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberResponseBuilder();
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
