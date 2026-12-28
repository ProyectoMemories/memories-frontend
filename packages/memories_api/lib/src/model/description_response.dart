//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/description_author_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'description_response.g.dart';

/// DescriptionResponse
///
/// Properties:
/// * [id]
/// * [photoId] - La foto de este texto; null si es suelto (D34).
/// * [text] - De 1 a 2000 caracteres (RN-36).
/// * [writtenBy] - null si la cuenta ya no existe (RN-15): la app muestra \"Escrito por una cuenta eliminada\".
/// * [createdAt]
/// * [updatedAt]
/// * [canChange] - Si tú puedes cambiarlo: en uno suelto, si lo escribiste (RN-90); en el de una foto, si puedes ponerle otro texto con PUT (RN-91).
/// * [canDelete] - Si tú puedes borrarlo: su autor o el dueño (RN-54).
@BuiltValue()
abstract class DescriptionResponse
    implements Built<DescriptionResponse, DescriptionResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// La foto de este texto; null si es suelto (D34).
  @BuiltValueField(wireName: r'photo_id')
  String? get photoId;

  /// De 1 a 2000 caracteres (RN-36).
  @BuiltValueField(wireName: r'text')
  String get text;

  /// null si la cuenta ya no existe (RN-15): la app muestra \"Escrito por una cuenta eliminada\".
  @BuiltValueField(wireName: r'written_by')
  DescriptionAuthorResponse? get writtenBy;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  /// Si tú puedes cambiarlo: en uno suelto, si lo escribiste (RN-90); en el de una foto, si puedes ponerle otro texto con PUT (RN-91).
  @BuiltValueField(wireName: r'can_change')
  bool get canChange;

  /// Si tú puedes borrarlo: su autor o el dueño (RN-54).
  @BuiltValueField(wireName: r'can_delete')
  bool get canDelete;

  DescriptionResponse._();

  factory DescriptionResponse([void updates(DescriptionResponseBuilder b)]) =
      _$DescriptionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DescriptionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DescriptionResponse> get serializer =>
      _$DescriptionResponseSerializer();
}

class _$DescriptionResponseSerializer
    implements PrimitiveSerializer<DescriptionResponse> {
  @override
  final Iterable<Type> types = const [
    DescriptionResponse,
    _$DescriptionResponse
  ];

  @override
  final String wireName = r'DescriptionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DescriptionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'photo_id';
    yield object.photoId == null
        ? null
        : serializers.serialize(
            object.photoId,
            specifiedType: const FullType.nullable(String),
          );
    yield r'text';
    yield serializers.serialize(
      object.text,
      specifiedType: const FullType(String),
    );
    yield r'written_by';
    yield object.writtenBy == null
        ? null
        : serializers.serialize(
            object.writtenBy,
            specifiedType: const FullType.nullable(DescriptionAuthorResponse),
          );
    yield r'created_at';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'updated_at';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'can_change';
    yield serializers.serialize(
      object.canChange,
      specifiedType: const FullType(bool),
    );
    yield r'can_delete';
    yield serializers.serialize(
      object.canDelete,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DescriptionResponse object, {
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
    required DescriptionResponseBuilder result,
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
        case r'photo_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.photoId = valueDes;
          break;
        case r'text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.text = valueDes;
          break;
        case r'written_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DescriptionAuthorResponse),
          ) as DescriptionAuthorResponse?;
          if (valueDes == null) continue;
          result.writtenBy.replace(valueDes);
          break;
        case r'created_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'updated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        case r'can_change':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.canChange = valueDes;
          break;
        case r'can_delete':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.canDelete = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DescriptionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DescriptionResponseBuilder();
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
