//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_role_request.g.dart';

/// Cambiar el rol de un miembro (A3b, RN-69).
///
/// Properties:
/// * [role]
@BuiltValue()
abstract class MemberRoleRequest
    implements Built<MemberRoleRequest, MemberRoleRequestBuilder> {
  @BuiltValueField(wireName: r'role')
  MemberRoleRequestRoleEnum get role;
  // enum roleEnum {  editor,  viewer,  };

  MemberRoleRequest._();

  factory MemberRoleRequest([void updates(MemberRoleRequestBuilder b)]) =
      _$MemberRoleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberRoleRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberRoleRequest> get serializer =>
      _$MemberRoleRequestSerializer();
}

class _$MemberRoleRequestSerializer
    implements PrimitiveSerializer<MemberRoleRequest> {
  @override
  final Iterable<Type> types = const [MemberRoleRequest, _$MemberRoleRequest];

  @override
  final String wireName = r'MemberRoleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberRoleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(MemberRoleRequestRoleEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberRoleRequest object, {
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
    required MemberRoleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemberRoleRequestRoleEnum),
          ) as MemberRoleRequestRoleEnum;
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
  MemberRoleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberRoleRequestBuilder();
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

class MemberRoleRequestRoleEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'editor')
  static const MemberRoleRequestRoleEnum editor =
      _$memberRoleRequestRoleEnum_editor;
  @BuiltValueEnumConst(wireName: r'viewer')
  static const MemberRoleRequestRoleEnum viewer =
      _$memberRoleRequestRoleEnum_viewer;

  static Serializer<MemberRoleRequestRoleEnum> get serializer =>
      _$memberRoleRequestRoleEnumSerializer;

  const MemberRoleRequestRoleEnum._(String name) : super(name);

  static BuiltSet<MemberRoleRequestRoleEnum> get values =>
      _$memberRoleRequestRoleEnumValues;
  static MemberRoleRequestRoleEnum valueOf(String name) =>
      _$memberRoleRequestRoleEnumValueOf(name);
}
