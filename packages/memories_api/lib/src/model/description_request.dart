//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'description_request.g.dart';

/// DescriptionRequest
///
/// Properties:
/// * [text] - De 1 a 2000 caracteres sin contar los espacios de los bordes.
@BuiltValue()
abstract class DescriptionRequest
    implements Built<DescriptionRequest, DescriptionRequestBuilder> {
  /// De 1 a 2000 caracteres sin contar los espacios de los bordes.
  @BuiltValueField(wireName: r'text')
  String get text;

  DescriptionRequest._();

  factory DescriptionRequest([void updates(DescriptionRequestBuilder b)]) =
      _$DescriptionRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DescriptionRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DescriptionRequest> get serializer =>
      _$DescriptionRequestSerializer();
}

class _$DescriptionRequestSerializer
    implements PrimitiveSerializer<DescriptionRequest> {
  @override
  final Iterable<Type> types = const [DescriptionRequest, _$DescriptionRequest];

  @override
  final String wireName = r'DescriptionRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DescriptionRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DescriptionRequest object, {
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
    required DescriptionRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DescriptionRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DescriptionRequestBuilder();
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
