//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/memory_item_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'generate_memory_request.g.dart';

/// GenerateMemoryRequest
///
/// Properties:
/// * [title] - De 1 a 100 caracteres sin contar los espacios de los bordes.
/// * [items] - En el orden del recuerdo (D37); hasta 10 fotos (RN-31).
@BuiltValue()
abstract class GenerateMemoryRequest
    implements Built<GenerateMemoryRequest, GenerateMemoryRequestBuilder> {
  /// De 1 a 100 caracteres sin contar los espacios de los bordes.
  @BuiltValueField(wireName: r'title')
  String get title;

  /// En el orden del recuerdo (D37); hasta 10 fotos (RN-31).
  @BuiltValueField(wireName: r'items')
  BuiltList<MemoryItemRequest> get items;

  GenerateMemoryRequest._();

  factory GenerateMemoryRequest(
      [void updates(GenerateMemoryRequestBuilder b)]) = _$GenerateMemoryRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GenerateMemoryRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GenerateMemoryRequest> get serializer =>
      _$GenerateMemoryRequestSerializer();
}

class _$GenerateMemoryRequestSerializer
    implements PrimitiveSerializer<GenerateMemoryRequest> {
  @override
  final Iterable<Type> types = const [
    GenerateMemoryRequest,
    _$GenerateMemoryRequest
  ];

  @override
  final String wireName = r'GenerateMemoryRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GenerateMemoryRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(MemoryItemRequest)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GenerateMemoryRequest object, {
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
    required GenerateMemoryRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType:
                const FullType(BuiltList, [FullType(MemoryItemRequest)]),
          ) as BuiltList<MemoryItemRequest>;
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
  GenerateMemoryRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GenerateMemoryRequestBuilder();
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
