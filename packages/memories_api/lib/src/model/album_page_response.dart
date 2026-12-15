//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/album_list_item_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_page_response.g.dart';

/// AlbumPageResponse
///
/// Properties:
/// * [items]
/// * [nextCursor] - Para pedir la página siguiente; null en la última.
@BuiltValue()
abstract class AlbumPageResponse
    implements Built<AlbumPageResponse, AlbumPageResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AlbumListItemResponse> get items;

  /// Para pedir la página siguiente; null en la última.
  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  AlbumPageResponse._();

  factory AlbumPageResponse([void updates(AlbumPageResponseBuilder b)]) =
      _$AlbumPageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AlbumPageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AlbumPageResponse> get serializer =>
      _$AlbumPageResponseSerializer();
}

class _$AlbumPageResponseSerializer
    implements PrimitiveSerializer<AlbumPageResponse> {
  @override
  final Iterable<Type> types = const [AlbumPageResponse, _$AlbumPageResponse];

  @override
  final String wireName = r'AlbumPageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AlbumPageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType:
          const FullType(BuiltList, [FullType(AlbumListItemResponse)]),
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
    AlbumPageResponse object, {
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
    required AlbumPageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType:
                const FullType(BuiltList, [FullType(AlbumListItemResponse)]),
          ) as BuiltList<AlbumListItemResponse>;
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
  AlbumPageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AlbumPageResponseBuilder();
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
