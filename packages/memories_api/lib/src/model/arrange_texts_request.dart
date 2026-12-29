//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'arrange_texts_request.g.dart';

/// Todos los textos sueltos del álbum, una vez cada uno, en el orden nuevo (RN-94).
///
/// Properties:
/// * [descriptionIds]
@BuiltValue()
abstract class ArrangeTextsRequest
    implements Built<ArrangeTextsRequest, ArrangeTextsRequestBuilder> {
  @BuiltValueField(wireName: r'description_ids')
  BuiltList<String> get descriptionIds;

  ArrangeTextsRequest._();

  factory ArrangeTextsRequest([void updates(ArrangeTextsRequestBuilder b)]) =
      _$ArrangeTextsRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ArrangeTextsRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ArrangeTextsRequest> get serializer =>
      _$ArrangeTextsRequestSerializer();
}

class _$ArrangeTextsRequestSerializer
    implements PrimitiveSerializer<ArrangeTextsRequest> {
  @override
  final Iterable<Type> types = const [
    ArrangeTextsRequest,
    _$ArrangeTextsRequest
  ];

  @override
  final String wireName = r'ArrangeTextsRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ArrangeTextsRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'description_ids';
    yield serializers.serialize(
      object.descriptionIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ArrangeTextsRequest object, {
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
    required ArrangeTextsRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'description_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.descriptionIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ArrangeTextsRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ArrangeTextsRequestBuilder();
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
