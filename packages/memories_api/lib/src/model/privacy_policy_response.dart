//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'privacy_policy_response.g.dart';

/// PrivacyPolicyResponse
///
/// Properties:
/// * [version] - La versión que se guarda al aceptarla (RN-50).
/// * [text] - Markdown sencillo: títulos, párrafos, listas y negritas.
@BuiltValue()
abstract class PrivacyPolicyResponse
    implements Built<PrivacyPolicyResponse, PrivacyPolicyResponseBuilder> {
  /// La versión que se guarda al aceptarla (RN-50).
  @BuiltValueField(wireName: r'version')
  String get version;

  /// Markdown sencillo: títulos, párrafos, listas y negritas.
  @BuiltValueField(wireName: r'text')
  String get text;

  PrivacyPolicyResponse._();

  factory PrivacyPolicyResponse(
      [void updates(PrivacyPolicyResponseBuilder b)]) = _$PrivacyPolicyResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PrivacyPolicyResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PrivacyPolicyResponse> get serializer =>
      _$PrivacyPolicyResponseSerializer();
}

class _$PrivacyPolicyResponseSerializer
    implements PrimitiveSerializer<PrivacyPolicyResponse> {
  @override
  final Iterable<Type> types = const [
    PrivacyPolicyResponse,
    _$PrivacyPolicyResponse
  ];

  @override
  final String wireName = r'PrivacyPolicyResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PrivacyPolicyResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(String),
    );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PrivacyPolicyResponse object, {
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
    required PrivacyPolicyResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.version = valueDes;
          break;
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
  PrivacyPolicyResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PrivacyPolicyResponseBuilder();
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
