//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'deactivate_account_request.g.dart';

/// DeactivateAccountRequest
///
/// Properties:
/// * [currentPassword]
@BuiltValue()
abstract class DeactivateAccountRequest
    implements
        Built<DeactivateAccountRequest, DeactivateAccountRequestBuilder> {
  @BuiltValueField(wireName: r'current_password')
  String get currentPassword;

  DeactivateAccountRequest._();

  factory DeactivateAccountRequest(
          [void updates(DeactivateAccountRequestBuilder b)]) =
      _$DeactivateAccountRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DeactivateAccountRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DeactivateAccountRequest> get serializer =>
      _$DeactivateAccountRequestSerializer();
}

class _$DeactivateAccountRequestSerializer
    implements PrimitiveSerializer<DeactivateAccountRequest> {
  @override
  final Iterable<Type> types = const [
    DeactivateAccountRequest,
    _$DeactivateAccountRequest
  ];

  @override
  final String wireName = r'DeactivateAccountRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DeactivateAccountRequest object, {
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
    DeactivateAccountRequest object, {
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
    required DeactivateAccountRequestBuilder result,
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
  DeactivateAccountRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DeactivateAccountRequestBuilder();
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
