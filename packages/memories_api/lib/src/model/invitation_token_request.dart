//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_token_request.g.dart';

/// El token del enlace va en el cuerpo y no en la ruta: así no queda en los logs de acceso (design §9.1).
///
/// Properties:
/// * [token]
@BuiltValue()
abstract class InvitationTokenRequest
    implements Built<InvitationTokenRequest, InvitationTokenRequestBuilder> {
  @BuiltValueField(wireName: r'token')
  String get token;

  InvitationTokenRequest._();

  factory InvitationTokenRequest(
          [void updates(InvitationTokenRequestBuilder b)]) =
      _$InvitationTokenRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationTokenRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationTokenRequest> get serializer =>
      _$InvitationTokenRequestSerializer();
}

class _$InvitationTokenRequestSerializer
    implements PrimitiveSerializer<InvitationTokenRequest> {
  @override
  final Iterable<Type> types = const [
    InvitationTokenRequest,
    _$InvitationTokenRequest
  ];

  @override
  final String wireName = r'InvitationTokenRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationTokenRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'token';
    yield serializers.serialize(
      object.token,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationTokenRequest object, {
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
    required InvitationTokenRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.token = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationTokenRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationTokenRequestBuilder();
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
