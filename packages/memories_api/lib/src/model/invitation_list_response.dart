//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/invitation_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_list_response.g.dart';

/// InvitationListResponse
///
/// Properties:
/// * [items] - Pendientes, de la más nueva a la más antigua.
@BuiltValue()
abstract class InvitationListResponse
    implements Built<InvitationListResponse, InvitationListResponseBuilder> {
  /// Pendientes, de la más nueva a la más antigua.
  @BuiltValueField(wireName: r'items')
  BuiltList<InvitationResponse> get items;

  InvitationListResponse._();

  factory InvitationListResponse(
          [void updates(InvitationListResponseBuilder b)]) =
      _$InvitationListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationListResponse> get serializer =>
      _$InvitationListResponseSerializer();
}

class _$InvitationListResponseSerializer
    implements PrimitiveSerializer<InvitationListResponse> {
  @override
  final Iterable<Type> types = const [
    InvitationListResponse,
    _$InvitationListResponse
  ];

  @override
  final String wireName = r'InvitationListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(InvitationResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationListResponse object, {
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
    required InvitationListResponseBuilder result,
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
                const FullType(BuiltList, [FullType(InvitationResponse)]),
          ) as BuiltList<InvitationResponse>;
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
  InvitationListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationListResponseBuilder();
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
