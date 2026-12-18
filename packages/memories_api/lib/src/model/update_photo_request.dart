//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/location_request.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'update_photo_request.g.dart';

/// La fecha va completa (P4 de A4d): si llega `year`, `month` o `day`, la fecha nueva son los tres y los que faltan cuentan como null (`month` null: solo el año; `day` null: mes y año, RN-85). Sin año: invalid_photo_date. `location` null quita el lugar.
///
/// Properties:
/// * [year]
/// * [month]
/// * [day]
/// * [location]
@BuiltValue()
abstract class UpdatePhotoRequest
    implements Built<UpdatePhotoRequest, UpdatePhotoRequestBuilder> {
  @BuiltValueField(wireName: r'year')
  int? get year;

  @BuiltValueField(wireName: r'month')
  int? get month;

  @BuiltValueField(wireName: r'day')
  int? get day;

  @BuiltValueField(wireName: r'location')
  LocationRequest? get location;

  UpdatePhotoRequest._();

  factory UpdatePhotoRequest([void updates(UpdatePhotoRequestBuilder b)]) =
      _$UpdatePhotoRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UpdatePhotoRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UpdatePhotoRequest> get serializer =>
      _$UpdatePhotoRequestSerializer();
}

class _$UpdatePhotoRequestSerializer
    implements PrimitiveSerializer<UpdatePhotoRequest> {
  @override
  final Iterable<Type> types = const [UpdatePhotoRequest, _$UpdatePhotoRequest];

  @override
  final String wireName = r'UpdatePhotoRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UpdatePhotoRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.year != null) {
      yield r'year';
      yield serializers.serialize(
        object.year,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.month != null) {
      yield r'month';
      yield serializers.serialize(
        object.month,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.day != null) {
      yield r'day';
      yield serializers.serialize(
        object.day,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.location != null) {
      yield r'location';
      yield serializers.serialize(
        object.location,
        specifiedType: const FullType.nullable(LocationRequest),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UpdatePhotoRequest object, {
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
    required UpdatePhotoRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'year':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.year = valueDes;
          break;
        case r'month':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.month = valueDes;
          break;
        case r'day':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.day = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LocationRequest),
          ) as LocationRequest?;
          if (valueDes == null) continue;
          result.location.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UpdatePhotoRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UpdatePhotoRequestBuilder();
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
