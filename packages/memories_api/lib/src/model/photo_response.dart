//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/location_response.dart';
import 'package:memories_api/src/model/photo_uploader_response.dart';
import 'package:memories_api/src/model/description_response.dart';
import 'package:memories_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'photo_response.g.dart';

/// PhotoResponse
///
/// Properties:
/// * [id]
/// * [takenOn] - Fecha de la foto. Con date_precision year es el 1 de enero; con month, el día 1 (RN-62, RN-85).
/// * [datePrecision] - Qué se conoce de la fecha: el año, mes y año, o el día (RN-85).
/// * [widthPx]
/// * [heightPx]
/// * [uploadedBy] - null si la cuenta ya no existe (RN-15).
/// * [createdAt]
/// * [location] - null si la foto no tiene lugar (HU-23).
/// * [description] - Su texto (A5, HU-37); null si no tiene.
@BuiltValue()
abstract class PhotoResponse
    implements Built<PhotoResponse, PhotoResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Fecha de la foto. Con date_precision year es el 1 de enero; con month, el día 1 (RN-62, RN-85).
  @BuiltValueField(wireName: r'taken_on')
  Date get takenOn;

  /// Qué se conoce de la fecha: el año, mes y año, o el día (RN-85).
  @BuiltValueField(wireName: r'date_precision')
  PhotoResponseDatePrecisionEnum get datePrecision;
  // enum datePrecisionEnum {  year,  month,  day,  };

  @BuiltValueField(wireName: r'width_px')
  int get widthPx;

  @BuiltValueField(wireName: r'height_px')
  int get heightPx;

  /// null si la cuenta ya no existe (RN-15).
  @BuiltValueField(wireName: r'uploaded_by')
  PhotoUploaderResponse? get uploadedBy;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  /// null si la foto no tiene lugar (HU-23).
  @BuiltValueField(wireName: r'location')
  LocationResponse? get location;

  /// Su texto (A5, HU-37); null si no tiene.
  @BuiltValueField(wireName: r'description')
  DescriptionResponse? get description;

  PhotoResponse._();

  factory PhotoResponse([void updates(PhotoResponseBuilder b)]) =
      _$PhotoResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PhotoResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PhotoResponse> get serializer =>
      _$PhotoResponseSerializer();
}

class _$PhotoResponseSerializer implements PrimitiveSerializer<PhotoResponse> {
  @override
  final Iterable<Type> types = const [PhotoResponse, _$PhotoResponse];

  @override
  final String wireName = r'PhotoResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PhotoResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'taken_on';
    yield serializers.serialize(
      object.takenOn,
      specifiedType: const FullType(Date),
    );
    yield r'date_precision';
    yield serializers.serialize(
      object.datePrecision,
      specifiedType: const FullType(PhotoResponseDatePrecisionEnum),
    );
    yield r'width_px';
    yield serializers.serialize(
      object.widthPx,
      specifiedType: const FullType(int),
    );
    yield r'height_px';
    yield serializers.serialize(
      object.heightPx,
      specifiedType: const FullType(int),
    );
    yield r'uploaded_by';
    yield object.uploadedBy == null
        ? null
        : serializers.serialize(
            object.uploadedBy,
            specifiedType: const FullType.nullable(PhotoUploaderResponse),
          );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'location';
    yield object.location == null
        ? null
        : serializers.serialize(
            object.location,
            specifiedType: const FullType.nullable(LocationResponse),
          );
    yield r'description';
    yield object.description == null
        ? null
        : serializers.serialize(
            object.description,
            specifiedType: const FullType.nullable(DescriptionResponse),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    PhotoResponse object, {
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
    required PhotoResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'taken_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.takenOn = valueDes;
          break;
        case r'date_precision':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PhotoResponseDatePrecisionEnum),
          ) as PhotoResponseDatePrecisionEnum;
          result.datePrecision = valueDes;
          break;
        case r'width_px':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.widthPx = valueDes;
          break;
        case r'height_px':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.heightPx = valueDes;
          break;
        case r'uploaded_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PhotoUploaderResponse),
          ) as PhotoUploaderResponse?;
          if (valueDes == null) continue;
          result.uploadedBy.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'location':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(LocationResponse),
          ) as LocationResponse?;
          if (valueDes == null) continue;
          result.location.replace(valueDes);
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DescriptionResponse),
          ) as DescriptionResponse?;
          if (valueDes == null) continue;
          result.description.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PhotoResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PhotoResponseBuilder();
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

/// Qué se conoce de la fecha: el año, mes y año, o el día (RN-85).
class PhotoResponseDatePrecisionEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'year')
  static const PhotoResponseDatePrecisionEnum year =
      _$photoResponseDatePrecisionEnum_year;
  @BuiltValueEnumConst(wireName: r'month')
  static const PhotoResponseDatePrecisionEnum month =
      _$photoResponseDatePrecisionEnum_month;
  @BuiltValueEnumConst(wireName: r'day')
  static const PhotoResponseDatePrecisionEnum day =
      _$photoResponseDatePrecisionEnum_day;

  static Serializer<PhotoResponseDatePrecisionEnum> get serializer =>
      _$photoResponseDatePrecisionEnumSerializer;

  const PhotoResponseDatePrecisionEnum._(String name) : super(name);

  static BuiltSet<PhotoResponseDatePrecisionEnum> get values =>
      _$photoResponseDatePrecisionEnumValues;
  static PhotoResponseDatePrecisionEnum valueOf(String name) =>
      _$photoResponseDatePrecisionEnumValueOf(name);
}
