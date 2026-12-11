//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/base_category.dart';
import 'package:memories_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'create_album_request.g.dart';

/// CreateAlbumRequest
///
/// Properties:
/// * [name]
/// * [baseCategory]
/// * [customCategory]
/// * [description]
/// * [dateStart]
/// * [dateEnd]
@BuiltValue()
abstract class CreateAlbumRequest
    implements Built<CreateAlbumRequest, CreateAlbumRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'base_category')
  BaseCategory? get baseCategory;
  // enum baseCategoryEnum {  family,  friends,  partner,  travel,  celebrations,  studies,  work,  personal,  };

  @BuiltValueField(wireName: r'custom_category')
  String? get customCategory;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'date_start')
  Date? get dateStart;

  @BuiltValueField(wireName: r'date_end')
  Date? get dateEnd;

  CreateAlbumRequest._();

  factory CreateAlbumRequest([void updates(CreateAlbumRequestBuilder b)]) =
      _$CreateAlbumRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CreateAlbumRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CreateAlbumRequest> get serializer =>
      _$CreateAlbumRequestSerializer();
}

class _$CreateAlbumRequestSerializer
    implements PrimitiveSerializer<CreateAlbumRequest> {
  @override
  final Iterable<Type> types = const [CreateAlbumRequest, _$CreateAlbumRequest];

  @override
  final String wireName = r'CreateAlbumRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CreateAlbumRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.baseCategory != null) {
      yield r'base_category';
      yield serializers.serialize(
        object.baseCategory,
        specifiedType: const FullType.nullable(BaseCategory),
      );
    }
    if (object.customCategory != null) {
      yield r'custom_category';
      yield serializers.serialize(
        object.customCategory,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.dateStart != null) {
      yield r'date_start';
      yield serializers.serialize(
        object.dateStart,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.dateEnd != null) {
      yield r'date_end';
      yield serializers.serialize(
        object.dateEnd,
        specifiedType: const FullType.nullable(Date),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CreateAlbumRequest object, {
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
    required CreateAlbumRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'base_category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BaseCategory),
          ) as BaseCategory?;
          if (valueDes == null) continue;
          result.baseCategory = valueDes;
          break;
        case r'custom_category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.customCategory = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        case r'date_start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.dateStart = valueDes;
          break;
        case r'date_end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.dateEnd = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CreateAlbumRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CreateAlbumRequestBuilder();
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
