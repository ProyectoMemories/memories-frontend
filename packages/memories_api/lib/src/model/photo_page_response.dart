//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/photo_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'photo_page_response.g.dart';

/// PhotoPageResponse
///
/// Properties:
/// * [items]
/// * [nextCursor] - Texto opaco para pedir la página siguiente (se manda tal cual en cursor); null en la última.
@BuiltValue()
abstract class PhotoPageResponse
    implements Built<PhotoPageResponse, PhotoPageResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<PhotoResponse> get items;

  /// Texto opaco para pedir la página siguiente (se manda tal cual en cursor); null en la última.
  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  PhotoPageResponse._();

  factory PhotoPageResponse([void updates(PhotoPageResponseBuilder b)]) =
      _$PhotoPageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PhotoPageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PhotoPageResponse> get serializer =>
      _$PhotoPageResponseSerializer();
}

class _$PhotoPageResponseSerializer
    implements PrimitiveSerializer<PhotoPageResponse> {
  @override
  final Iterable<Type> types = const [PhotoPageResponse, _$PhotoPageResponse];

  @override
  final String wireName = r'PhotoPageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PhotoPageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(PhotoResponse)]),
    );
    yield r'next_cursor';
    yield object.nextCursor == null
        ? null
        : serializers.serialize(
            object.nextCursor,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    PhotoPageResponse object, {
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
    required PhotoPageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(PhotoResponse)]),
          ) as BuiltList<PhotoResponse>;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PhotoPageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PhotoPageResponseBuilder();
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
