//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'add_tag_request.g.dart';

/// Una etiqueta como la escribe la persona: con o sin '#' (HU-06).
///
/// Properties:
/// * [name]
@BuiltValue()
abstract class AddTagRequest
    implements Built<AddTagRequest, AddTagRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  AddTagRequest._();

  factory AddTagRequest([void updates(AddTagRequestBuilder b)]) =
      _$AddTagRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AddTagRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AddTagRequest> get serializer =>
      _$AddTagRequestSerializer();
}

class _$AddTagRequestSerializer implements PrimitiveSerializer<AddTagRequest> {
  @override
  final Iterable<Type> types = const [AddTagRequest, _$AddTagRequest];

  @override
  final String wireName = r'AddTagRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AddTagRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AddTagRequest object, {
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
    required AddTagRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AddTagRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AddTagRequestBuilder();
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
