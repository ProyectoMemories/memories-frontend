//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/album_owner_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:memories_api/src/model/album_role.dart';
import 'package:memories_api/src/model/base_category.dart';
import 'package:memories_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_list_item_response.g.dart';

/// Un álbum de la lista: con su dueño, para \"COMPARTIDOS CONMIGO\" (A3b).
///
/// Properties:
/// * [id]
/// * [name]
/// * [baseCategory] - Una de las 8 base; null si la categoría es propia (RN-63).
/// * [customCategory] - Categoría propia de este álbum; null si es una base.
/// * [description]
/// * [dateStart] - Fecha única o inicio del rango.
/// * [dateEnd] - Fin del rango; null si es fecha única.
/// * [role] - Tu rol en el álbum (RN-03).
/// * [cover] - Portada: una foto del álbum, una imagen subida o null (RN-23, RN-24). Los bytes salen de GET /albums/{id}/cover.
/// * [coverPhotoId] - La foto de portada, cuando cover es 'photo'.
/// * [createdAt]
/// * [updatedAt]
/// * [owner] - En los tuyos eres tú; la app lo muestra en los compartidos.
@BuiltValue()
abstract class AlbumListItemResponse
    implements Built<AlbumListItemResponse, AlbumListItemResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// Una de las 8 base; null si la categoría es propia (RN-63).
  @BuiltValueField(wireName: r'base_category')
  BaseCategory? get baseCategory;
  // enum baseCategoryEnum {  family,  friends,  partner,  travel,  celebrations,  studies,  work,  personal,  };

  /// Categoría propia de este álbum; null si es una base.
  @BuiltValueField(wireName: r'custom_category')
  String? get customCategory;

  @BuiltValueField(wireName: r'description')
  String? get description;

  /// Fecha única o inicio del rango.
  @BuiltValueField(wireName: r'date_start')
  Date? get dateStart;

  /// Fin del rango; null si es fecha única.
  @BuiltValueField(wireName: r'date_end')
  Date? get dateEnd;

  /// Tu rol en el álbum (RN-03).
  @BuiltValueField(wireName: r'role')
  AlbumRole get role;
  // enum roleEnum {  owner,  editor,  viewer,  };

  /// Portada: una foto del álbum, una imagen subida o null (RN-23, RN-24). Los bytes salen de GET /albums/{id}/cover.
  @BuiltValueField(wireName: r'cover')
  AlbumListItemResponseCoverEnum? get cover;
  // enum coverEnum {  photo,  upload,  };

  /// La foto de portada, cuando cover es 'photo'.
  @BuiltValueField(wireName: r'cover_photo_id')
  String? get coverPhotoId;

  @BuiltValueField(wireName: r'created_at')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updated_at')
  DateTime get updatedAt;

  /// En los tuyos eres tú; la app lo muestra en los compartidos.
  @BuiltValueField(wireName: r'owner')
  AlbumOwnerResponse get owner;

  AlbumListItemResponse._();

  factory AlbumListItemResponse(
      [void updates(AlbumListItemResponseBuilder b)]) = _$AlbumListItemResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AlbumListItemResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AlbumListItemResponse> get serializer =>
      _$AlbumListItemResponseSerializer();
}

class _$AlbumListItemResponseSerializer
    implements PrimitiveSerializer<AlbumListItemResponse> {
  @override
  final Iterable<Type> types = const [
    AlbumListItemResponse,
    _$AlbumListItemResponse
  ];

  @override
  final String wireName = r'AlbumListItemResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AlbumListItemResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'base_category';
    yield object.baseCategory == null
        ? null
        : serializers.serialize(
            object.baseCategory,
            specifiedType: const FullType.nullable(BaseCategory),
          );
    yield r'custom_category';
    yield object.customCategory == null
        ? null
        : serializers.serialize(
            object.customCategory,
            specifiedType: const FullType.nullable(String),
          );
    yield r'description';
    yield object.description == null
        ? null
        : serializers.serialize(
            object.description,
            specifiedType: const FullType.nullable(String),
          );
    yield r'date_start';
    yield object.dateStart == null
        ? null
        : serializers.serialize(
            object.dateStart,
            specifiedType: const FullType.nullable(Date),
          );
    yield r'date_end';
    yield object.dateEnd == null
        ? null
        : serializers.serialize(
            object.dateEnd,
            specifiedType: const FullType.nullable(Date),
          );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(AlbumRole),
    );
    yield r'cover';
    yield object.cover == null
        ? null
        : serializers.serialize(
            object.cover,
            specifiedType:
                const FullType.nullable(AlbumListItemResponseCoverEnum),
          );
    yield r'cover_photo_id';
    yield object.coverPhotoId == null
        ? null
        : serializers.serialize(
            object.coverPhotoId,
            specifiedType: const FullType.nullable(String),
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
    yield r'owner';
    yield serializers.serialize(
      object.owner,
      specifiedType: const FullType(AlbumOwnerResponse),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AlbumListItemResponse object, {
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
    required AlbumListItemResponseBuilder result,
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
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumRole),
          ) as AlbumRole;
          result.role = valueDes;
          break;
        case r'cover':
          final valueDes = serializers.deserialize(
            value,
            specifiedType:
                const FullType.nullable(AlbumListItemResponseCoverEnum),
          ) as AlbumListItemResponseCoverEnum?;
          if (valueDes == null) continue;
          result.cover = valueDes;
          break;
        case r'cover_photo_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.coverPhotoId = valueDes;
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
        case r'owner':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumOwnerResponse),
          ) as AlbumOwnerResponse;
          result.owner.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AlbumListItemResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AlbumListItemResponseBuilder();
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

/// Portada: una foto del álbum, una imagen subida o null (RN-23, RN-24). Los bytes salen de GET /albums/{id}/cover.
class AlbumListItemResponseCoverEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'photo')
  static const AlbumListItemResponseCoverEnum photo =
      _$albumListItemResponseCoverEnum_photo;
  @BuiltValueEnumConst(wireName: r'upload')
  static const AlbumListItemResponseCoverEnum upload =
      _$albumListItemResponseCoverEnum_upload;

  static Serializer<AlbumListItemResponseCoverEnum> get serializer =>
      _$albumListItemResponseCoverEnumSerializer;

  const AlbumListItemResponseCoverEnum._(String name) : super(name);

  static BuiltSet<AlbumListItemResponseCoverEnum> get values =>
      _$albumListItemResponseCoverEnumValues;
  static AlbumListItemResponseCoverEnum valueOf(String name) =>
      _$albumListItemResponseCoverEnumValueOf(name);
}
