//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:memories_api/src/model/account_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_page_response.g.dart';

/// AccountPageResponse
///
/// Properties:
/// * [items]
/// * [nextCursor] - Pásalo como cursor para la página siguiente; null en la última.
@BuiltValue()
abstract class AccountPageResponse
    implements Built<AccountPageResponse, AccountPageResponseBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AccountResponse> get items;

  /// Pásalo como cursor para la página siguiente; null en la última.
  @BuiltValueField(wireName: r'next_cursor')
  String? get nextCursor;

  AccountPageResponse._();

  factory AccountPageResponse([void updates(AccountPageResponseBuilder b)]) =
      _$AccountPageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountPageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountPageResponse> get serializer =>
      _$AccountPageResponseSerializer();
}

class _$AccountPageResponseSerializer
    implements PrimitiveSerializer<AccountPageResponse> {
  @override
  final Iterable<Type> types = const [
    AccountPageResponse,
    _$AccountPageResponse
  ];

  @override
  final String wireName = r'AccountPageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountPageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AccountResponse)]),
    );
    yield r'next_cursor';
    yield object.nextCursor == null
        ? null
        : serializers.serialize(
            object.nextCursor,
            specifiedType: const FullType.nullable(String),
          );
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountPageResponse object, {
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
    required AccountPageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType:
                const FullType(BuiltList, [FullType(AccountResponse)]),
          ) as BuiltList<AccountResponse>;
          result.items.replace(valueDes);
          break;
        case r'next_cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountPageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountPageResponseBuilder();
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
