//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/member_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_list_response.g.dart';

/// MemberListResponse
///
/// Properties:
/// * [items] - El dueño primero; después los miembros por nombre.
@BuiltValue()
abstract class MemberListResponse
    implements Built<MemberListResponse, MemberListResponseBuilder> {
  /// El dueño primero; después los miembros por nombre.
  @BuiltValueField(wireName: r'items')
  BuiltList<MemberResponse> get items;

  MemberListResponse._();

  factory MemberListResponse([void updates(MemberListResponseBuilder b)]) =
      _$MemberListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberListResponse> get serializer =>
      _$MemberListResponseSerializer();
}

class _$MemberListResponseSerializer
    implements PrimitiveSerializer<MemberListResponse> {
  @override
  final Iterable<Type> types = const [MemberListResponse, _$MemberListResponse];

  @override
  final String wireName = r'MemberListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(MemberResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberListResponse object, {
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
    required MemberListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType:
                const FullType(BuiltList, [FullType(MemberResponse)]),
          ) as BuiltList<MemberResponse>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberListResponseBuilder();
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
