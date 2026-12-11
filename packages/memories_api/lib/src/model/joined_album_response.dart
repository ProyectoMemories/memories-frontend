//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/album_role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'joined_album_response.g.dart';

/// JoinedAlbumResponse
///
/// Properties:
/// * [albumId]
/// * [role] - Tu rol en el álbum; si ya eras miembro, el que tenías.
@BuiltValue()
abstract class JoinedAlbumResponse
    implements Built<JoinedAlbumResponse, JoinedAlbumResponseBuilder> {
  @BuiltValueField(wireName: r'album_id')
  String get albumId;

  /// Tu rol en el álbum; si ya eras miembro, el que tenías.
  @BuiltValueField(wireName: r'role')
  AlbumRole get role;
  // enum roleEnum {  owner,  editor,  viewer,  };

  JoinedAlbumResponse._();

  factory JoinedAlbumResponse([void updates(JoinedAlbumResponseBuilder b)]) =
      _$JoinedAlbumResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JoinedAlbumResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JoinedAlbumResponse> get serializer =>
      _$JoinedAlbumResponseSerializer();
}

class _$JoinedAlbumResponseSerializer
    implements PrimitiveSerializer<JoinedAlbumResponse> {
  @override
  final Iterable<Type> types = const [
    JoinedAlbumResponse,
    _$JoinedAlbumResponse
  ];

  @override
  final String wireName = r'JoinedAlbumResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JoinedAlbumResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'album_id';
    yield serializers.serialize(
      object.albumId,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AlbumRole),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JoinedAlbumResponse object, {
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
    required JoinedAlbumResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'album_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.albumId = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumRole),
          ) as AlbumRole;
          result.role = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JoinedAlbumResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JoinedAlbumResponseBuilder();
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
