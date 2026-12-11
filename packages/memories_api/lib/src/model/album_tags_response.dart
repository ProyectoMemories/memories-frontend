//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/tag_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_tags_response.g.dart';

/// AlbumTagsResponse
///
/// Properties:
/// * [tags]
@BuiltValue()
abstract class AlbumTagsResponse
    implements Built<AlbumTagsResponse, AlbumTagsResponseBuilder> {
  @BuiltValueField(wireName: r'tags')
  BuiltList<TagResponse> get tags;

  AlbumTagsResponse._();

  factory AlbumTagsResponse([void updates(AlbumTagsResponseBuilder b)]) =
      _$AlbumTagsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AlbumTagsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AlbumTagsResponse> get serializer =>
      _$AlbumTagsResponseSerializer();
}

class _$AlbumTagsResponseSerializer
    implements PrimitiveSerializer<AlbumTagsResponse> {
  @override
  final Iterable<Type> types = const [AlbumTagsResponse, _$AlbumTagsResponse];

  @override
  final String wireName = r'AlbumTagsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AlbumTagsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'tags';
    yield serializers.serialize(
      object.tags,
      specifiedType: const FullType(BuiltList, [FullType(TagResponse)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AlbumTagsResponse object, {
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
    required AlbumTagsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'tags':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TagResponse)]),
          ) as BuiltList<TagResponse>;
          result.tags.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AlbumTagsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AlbumTagsResponseBuilder();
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
