//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_owner_response.g.dart';

/// El dueño del álbum, sin su correo (RN-78).
///
/// Properties:
/// * [firstName]
/// * [paternalSurname]
/// * [username]
@BuiltValue()
abstract class AlbumOwnerResponse
    implements Built<AlbumOwnerResponse, AlbumOwnerResponseBuilder> {
  @BuiltValueField(wireName: r'first_name')
  String get firstName;

  @BuiltValueField(wireName: r'paternal_surname')
  String get paternalSurname;

  @BuiltValueField(wireName: r'username')
  String get username;

  AlbumOwnerResponse._();

  factory AlbumOwnerResponse([void updates(AlbumOwnerResponseBuilder b)]) =
      _$AlbumOwnerResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AlbumOwnerResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AlbumOwnerResponse> get serializer =>
      _$AlbumOwnerResponseSerializer();
}

class _$AlbumOwnerResponseSerializer
    implements PrimitiveSerializer<AlbumOwnerResponse> {
  @override
  final Iterable<Type> types = const [AlbumOwnerResponse, _$AlbumOwnerResponse];

  @override
  final String wireName = r'AlbumOwnerResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AlbumOwnerResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'first_name';
    yield serializers.serialize(
      object.firstName,
      specifiedType: const FullType(String),
    );
    yield r'paternal_surname';
    yield serializers.serialize(
      object.paternalSurname,
      specifiedType: const FullType(String),
    );
    yield r'username';
    yield serializers.serialize(
      object.username,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AlbumOwnerResponse object, {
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
    required AlbumOwnerResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'first_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.firstName = valueDes;
          break;
        case r'paternal_surname':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.paternalSurname = valueDes;
          break;
        case r'username':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.username = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AlbumOwnerResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AlbumOwnerResponseBuilder();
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
