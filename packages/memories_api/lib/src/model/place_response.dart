//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_response.g.dart';

/// Un lugar para elegir. La app guarda en la foto un nombre corto armado con `name` y `detail` (P5), no la dirección completa.
///
/// Properties:
/// * [name]
/// * [detail] - Localidad, región y país; puede venir vacío.
/// * [latitude]
/// * [longitude]
@BuiltValue()
abstract class PlaceResponse
    implements Built<PlaceResponse, PlaceResponseBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Localidad, región y país; puede venir vacío.
  @BuiltValueField(wireName: r'detail')
  String get detail;

  @BuiltValueField(wireName: r'latitude')
  num get latitude;

  @BuiltValueField(wireName: r'longitude')
  num get longitude;

  PlaceResponse._();

  factory PlaceResponse([void updates(PlaceResponseBuilder b)]) =
      _$PlaceResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceResponse> get serializer =>
      _$PlaceResponseSerializer();
}

class _$PlaceResponseSerializer implements PrimitiveSerializer<PlaceResponse> {
  @override
  final Iterable<Type> types = const [PlaceResponse, _$PlaceResponse];

  @override
  final String wireName = r'PlaceResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'detail';
    yield serializers.serialize(
      object.detail,
      specifiedType: const FullType(String),
    );
    yield r'latitude';
    yield serializers.serialize(
      object.latitude,
      specifiedType: const FullType(num),
    );
    yield r'longitude';
    yield serializers.serialize(
      object.longitude,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceResponse object, {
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
    required PlaceResponseBuilder result,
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
        case r'detail':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.detail = valueDes;
          break;
        case r'latitude':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.latitude = valueDes;
          break;
        case r'longitude':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.longitude = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlaceResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceResponseBuilder();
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
