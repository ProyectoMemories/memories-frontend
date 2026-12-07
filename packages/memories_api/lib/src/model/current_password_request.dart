//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'current_password_request.g.dart';

/// Solo la contraseña actual: desactivar (D87) y eliminar (D88) la cuenta.
///
/// Properties:
/// * [currentPassword]
@BuiltValue()
abstract class CurrentPasswordRequest
    implements Built<CurrentPasswordRequest, CurrentPasswordRequestBuilder> {
  @BuiltValueField(wireName: r'current_password')
  String get currentPassword;

  CurrentPasswordRequest._();

  factory CurrentPasswordRequest(
          [void updates(CurrentPasswordRequestBuilder b)]) =
      _$CurrentPasswordRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CurrentPasswordRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CurrentPasswordRequest> get serializer =>
      _$CurrentPasswordRequestSerializer();
}

class _$CurrentPasswordRequestSerializer
    implements PrimitiveSerializer<CurrentPasswordRequest> {
  @override
  final Iterable<Type> types = const [
    CurrentPasswordRequest,
    _$CurrentPasswordRequest
  ];

  @override
  final String wireName = r'CurrentPasswordRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CurrentPasswordRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'current_password';
    yield serializers.serialize(
      object.currentPassword,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CurrentPasswordRequest object, {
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
    required CurrentPasswordRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'current_password':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.currentPassword = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CurrentPasswordRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CurrentPasswordRequestBuilder();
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
