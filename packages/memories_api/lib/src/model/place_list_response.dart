//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/place_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_list_response.g.dart';

/// PlaceListResponse
///
/// Properties:
/// * [items] - Hasta 5; vacía si no hay.
@BuiltValue()
abstract class PlaceListResponse
    implements Built<PlaceListResponse, PlaceListResponseBuilder> {
  /// Hasta 5; vacía si no hay.
  @BuiltValueField(wireName: r'items')
  BuiltList<PlaceResponse> get items;

  PlaceListResponse._();

  factory PlaceListResponse([void updates(PlaceListResponseBuilder b)]) =
      _$PlaceListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceListResponse> get serializer =>
      _$PlaceListResponseSerializer();
}

class _$PlaceListResponseSerializer
    implements PrimitiveSerializer<PlaceListResponse> {
  @override
  final Iterable<Type> types = const [PlaceListResponse, _$PlaceListResponse];

  @override
  final String wireName = r'PlaceListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PlaceResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceListResponse object, {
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
    required PlaceListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PlaceResponse)]),
          ) as BuiltList<PlaceResponse>;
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
  PlaceListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceListResponseBuilder();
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
