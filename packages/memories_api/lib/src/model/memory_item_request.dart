//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'memory_item_request.g.dart';

/// MemoryItemRequest
///
/// Properties:
/// * [photoId] - Una foto del álbum (o description_id).
/// * [withDescription] - Si la foto va con su texto (RN-56).
/// * [descriptionId] - Un texto suelto del álbum (o photo_id).
@BuiltValue()
abstract class MemoryItemRequest
    implements Built<MemoryItemRequest, MemoryItemRequestBuilder> {
  /// Una foto del álbum (o description_id).
  @BuiltValueField(wireName: r'photo_id')
  String? get photoId;

  /// Si la foto va con su texto (RN-56).
  @BuiltValueField(wireName: r'with_description')
  bool? get withDescription;

  /// Un texto suelto del álbum (o photo_id).
  @BuiltValueField(wireName: r'description_id')
  String? get descriptionId;

  MemoryItemRequest._();

  factory MemoryItemRequest([void updates(MemoryItemRequestBuilder b)]) =
      _$MemoryItemRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemoryItemRequestBuilder b) =>
      b..withDescription = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemoryItemRequest> get serializer =>
      _$MemoryItemRequestSerializer();
}

class _$MemoryItemRequestSerializer
    implements PrimitiveSerializer<MemoryItemRequest> {
  @override
  final Iterable<Type> types = const [MemoryItemRequest, _$MemoryItemRequest];

  @override
  final String wireName = r'MemoryItemRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemoryItemRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.photoId != null) {
      yield r'photo_id';
      yield serializers.serialize(
        object.photoId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.withDescription != null) {
      yield r'with_description';
      yield serializers.serialize(
        object.withDescription,
        specifiedType: const FullType(bool),
      );
    }
    if (object.descriptionId != null) {
      yield r'description_id';
      yield serializers.serialize(
        object.descriptionId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MemoryItemRequest object, {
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
    required MemoryItemRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'photo_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.photoId = valueDes;
          break;
        case r'with_description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.withDescription = valueDes;
          break;
        case r'description_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.descriptionId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemoryItemRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemoryItemRequestBuilder();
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
