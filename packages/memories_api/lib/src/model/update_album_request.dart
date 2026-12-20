//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/base_category.dart';
import 'package:memories_api/src/model/photo_order.dart';
import 'package:memories_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'update_album_request.g.dart';

/// Lo que no llega no cambia (HU-04).  La categoría que llega reemplaza a la anterior, sea base o propia: basta mandar una (la otra puede llegar en null). Las dos con valor, o solo null, dan 422. La fecha completa se revisa en la entidad, junto con la guardada.
///
/// Properties:
/// * [name]
/// * [baseCategory]
/// * [customCategory]
/// * [description]
/// * [dateStart]
/// * [dateEnd]
/// * [photoOrder] - En qué orden se ven las fotos (RN-87)
@BuiltValue()
abstract class UpdateAlbumRequest
    implements Built<UpdateAlbumRequest, UpdateAlbumRequestBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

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

  /// En qué orden se ven las fotos (RN-87)
  @BuiltValueField(wireName: r'photo_order')
  PhotoOrder? get photoOrder;
  // enum photoOrderEnum {  taken_desc,  taken_asc,  uploaded_desc,  custom,  };

  UpdateAlbumRequest._();

  factory UpdateAlbumRequest([void updates(UpdateAlbumRequestBuilder b)]) =
      _$UpdateAlbumRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UpdateAlbumRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UpdateAlbumRequest> get serializer =>
      _$UpdateAlbumRequestSerializer();
}

class _$UpdateAlbumRequestSerializer
    implements PrimitiveSerializer<UpdateAlbumRequest> {
  @override
  final Iterable<Type> types = const [UpdateAlbumRequest, _$UpdateAlbumRequest];

  @override
  final String wireName = r'UpdateAlbumRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UpdateAlbumRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType.nullable(String),
      );
    }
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
    if (object.photoOrder != null) {
      yield r'photo_order';
      yield serializers.serialize(
        object.photoOrder,
        specifiedType: const FullType.nullable(PhotoOrder),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UpdateAlbumRequest object, {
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
    required UpdateAlbumRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
        case r'photo_order':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PhotoOrder),
          ) as PhotoOrder?;
          if (valueDes == null) continue;
          result.photoOrder = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UpdateAlbumRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UpdateAlbumRequestBuilder();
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
