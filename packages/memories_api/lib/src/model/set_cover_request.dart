//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'set_cover_request.g.dart';

/// Una foto del mismo álbum como portada (RN-23).
///
/// Properties:
/// * [photoId]
@BuiltValue()
abstract class SetCoverRequest
    implements Built<SetCoverRequest, SetCoverRequestBuilder> {
  @BuiltValueField(wireName: r'photo_id')
  String get photoId;

  SetCoverRequest._();

  factory SetCoverRequest([void updates(SetCoverRequestBuilder b)]) =
      _$SetCoverRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SetCoverRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SetCoverRequest> get serializer =>
      _$SetCoverRequestSerializer();
}

class _$SetCoverRequestSerializer
    implements PrimitiveSerializer<SetCoverRequest> {
  @override
  final Iterable<Type> types = const [SetCoverRequest, _$SetCoverRequest];

  @override
  final String wireName = r'SetCoverRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SetCoverRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'photo_id';
    yield serializers.serialize(
      object.photoId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SetCoverRequest object, {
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
    required SetCoverRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'photo_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.photoId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SetCoverRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SetCoverRequestBuilder();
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
