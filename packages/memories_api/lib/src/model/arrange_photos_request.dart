//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'arrange_photos_request.g.dart';

/// Todas las fotos del álbum, una vez cada una, en el orden nuevo (RN-88).
///
/// Properties:
/// * [photoIds]
@BuiltValue()
abstract class ArrangePhotosRequest
    implements Built<ArrangePhotosRequest, ArrangePhotosRequestBuilder> {
  @BuiltValueField(wireName: r'photo_ids')
  BuiltList<String> get photoIds;

  ArrangePhotosRequest._();

  factory ArrangePhotosRequest([void updates(ArrangePhotosRequestBuilder b)]) =
      _$ArrangePhotosRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ArrangePhotosRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ArrangePhotosRequest> get serializer =>
      _$ArrangePhotosRequestSerializer();
}

class _$ArrangePhotosRequestSerializer
    implements PrimitiveSerializer<ArrangePhotosRequest> {
  @override
  final Iterable<Type> types = const [
    ArrangePhotosRequest,
    _$ArrangePhotosRequest
  ];

  @override
  final String wireName = r'ArrangePhotosRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ArrangePhotosRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'photo_ids';
    yield serializers.serialize(
      object.photoIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ArrangePhotosRequest object, {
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
    required ArrangePhotosRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'photo_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.photoIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ArrangePhotosRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ArrangePhotosRequestBuilder();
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
