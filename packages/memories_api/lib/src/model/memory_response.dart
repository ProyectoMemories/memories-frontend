//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/memory_creator_response.dart';
import 'package:memories_api/src/model/memory_output.dart';
import 'package:memories_api/src/model/memory_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'memory_response.g.dart';

/// MemoryResponse
///
/// Properties:
/// * [id]
/// * [title] - De 1 a 100 caracteres (RN-36).
/// * [outputType] - collage si son solo fotos; book si hay algún texto (RN-57).
/// * [status] - generating mientras se arma; ready con sus páginas; failed si no se pudo armar (o si lleva más de 10 minutos generándose, P1).
/// * [generatedAt]
/// * [createdBy] - null si la cuenta ya no existe (RN-15).
/// * [pageCount] - 0 mientras se genera o si falló.
/// * [photoCount] - Para la tarjeta: \"3 fotos · 3 textos\".
/// * [textCount]
/// * [canDelete] - Si tú puedes borrarlo: el dueño, o el editor que lo generó (RN-33).
@BuiltValue()
abstract class MemoryResponse
    implements Built<MemoryResponse, MemoryResponseBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// De 1 a 100 caracteres (RN-36).
  @BuiltValueField(wireName: r'title')
  String get title;

  /// collage si son solo fotos; book si hay algún texto (RN-57).
  @BuiltValueField(wireName: r'output_type')
  MemoryOutput get outputType;
  // enum outputTypeEnum {  collage,  book,  };

  /// generating mientras se arma; ready con sus páginas; failed si no se pudo armar (o si lleva más de 10 minutos generándose, P1).
  @BuiltValueField(wireName: r'status')
  MemoryStatus get status;
  // enum statusEnum {  generating,  ready,  failed,  };

  @BuiltValueField(wireName: r'generated_at')
  DateTime get generatedAt;

  /// null si la cuenta ya no existe (RN-15).
  @BuiltValueField(wireName: r'created_by')
  MemoryCreatorResponse? get createdBy;

  /// 0 mientras se genera o si falló.
  @BuiltValueField(wireName: r'page_count')
  int get pageCount;

  /// Para la tarjeta: \"3 fotos · 3 textos\".
  @BuiltValueField(wireName: r'photo_count')
  int get photoCount;

  @BuiltValueField(wireName: r'text_count')
  int get textCount;

  /// Si tú puedes borrarlo: el dueño, o el editor que lo generó (RN-33).
  @BuiltValueField(wireName: r'can_delete')
  bool get canDelete;

  MemoryResponse._();

  factory MemoryResponse([void updates(MemoryResponseBuilder b)]) =
      _$MemoryResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemoryResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemoryResponse> get serializer =>
      _$MemoryResponseSerializer();
}

class _$MemoryResponseSerializer
    implements PrimitiveSerializer<MemoryResponse> {
  @override
  final Iterable<Type> types = const [MemoryResponse, _$MemoryResponse];

  @override
  final String wireName = r'MemoryResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemoryResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'output_type';
    yield serializers.serialize(
      object.outputType,
      specifiedType: const FullType(MemoryOutput),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MemoryStatus),
    );
    yield r'generated_at';
    yield serializers.serialize(
      object.generatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'created_by';
    yield object.createdBy == null
        ? null
        : serializers.serialize(
            object.createdBy,
            specifiedType: const FullType.nullable(MemoryCreatorResponse),
          );
    yield r'page_count';
    yield serializers.serialize(
      object.pageCount,
      specifiedType: const FullType(int),
    );
    yield r'photo_count';
    yield serializers.serialize(
      object.photoCount,
      specifiedType: const FullType(int),
    );
    yield r'text_count';
    yield serializers.serialize(
      object.textCount,
      specifiedType: const FullType(int),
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
    MemoryResponse object, {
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
    required MemoryResponseBuilder result,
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
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'output_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemoryOutput),
          ) as MemoryOutput;
          result.outputType = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemoryStatus),
          ) as MemoryStatus;
          result.status = valueDes;
          break;
        case r'generated_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.generatedAt = valueDes;
          break;
        case r'created_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MemoryCreatorResponse),
          ) as MemoryCreatorResponse?;
          if (valueDes == null) continue;
          result.createdBy.replace(valueDes);
          break;
        case r'page_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pageCount = valueDes;
          break;
        case r'photo_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.photoCount = valueDes;
          break;
        case r'text_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.textCount = valueDes;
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
  MemoryResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemoryResponseBuilder();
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
