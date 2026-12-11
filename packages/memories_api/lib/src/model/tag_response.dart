//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tag_response.g.dart';

/// TagResponse
///
/// Properties:
/// * [name] - En minúsculas y sin '#' (RN-73).
/// * [removable] - Si tú puedes quitarla (RN-72).
@BuiltValue()
abstract class TagResponse implements Built<TagResponse, TagResponseBuilder> {
  /// En minúsculas y sin '#' (RN-73).
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Si tú puedes quitarla (RN-72).
  @BuiltValueField(wireName: r'removable')
  bool get removable;

  TagResponse._();

  factory TagResponse([void updates(TagResponseBuilder b)]) = _$TagResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TagResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TagResponse> get serializer => _$TagResponseSerializer();
}

class _$TagResponseSerializer implements PrimitiveSerializer<TagResponse> {
  @override
  final Iterable<Type> types = const [TagResponse, _$TagResponse];

  @override
  final String wireName = r'TagResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TagResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'removable';
    yield serializers.serialize(
      object.removable,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TagResponse object, {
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
    required TagResponseBuilder result,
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
        case r'removable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.removable = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TagResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TagResponseBuilder();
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
